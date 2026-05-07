# =============================================================================
# test-scc-init.tcl - OpenMSX Test Script for SCC Initialization
# =============================================================================
# This Tcl script controls OpenMSX to run the SCC initialization test ROM.
# It monitors test execution and reports results.
#
# Usage:
#   openmsx -extb scc -carta tests/build/test-scc-init.rom -script tests/scripts/test-scc-init.tcl
#
# Memory Layout:
#   $F000-$F0FD: Individual test results (0=fail, 1=pass, $FF=not run)
#   $F0FE: Test count
#   $F0FF: Overall status (0=failed, 1=passed, $FF=in progress)
# =============================================================================

# Test configuration
set TEST_STATUS_ADDR 0xF0FF
set TEST_COUNT_ADDR  0xF0FE
set TEST_RESULTS_ADDR 0xF000
set MAX_FRAMES 180
set STATUS_IN_PROGRESS 0xFF
set STATUS_ALL_PASSED 0x01
set STATUS_FAILED 0x00

# Test names (must match test-scc-init.asm test order)
set test_names {
    "SCC_Detect returns success"
    "SCC_Found_Slot contains valid slot"
    "SCC_Init completes without crash"
    "Auto-morph Active flags cleared"
    "Volume registers initialized to zero"
}

# =============================================================================
# Helper Functions
# =============================================================================

proc read_byte {addr} {
    # Read a byte from memory
    # Note: peek returns signed value, convert to unsigned
    set value [peek $addr]
    if {$value < 0} {
        set value [expr {$value + 256}]
    }
    return $value
}

proc print_separator {} {
    puts "=========================================="
}

proc print_test_header {} {
    print_separator
    puts "SCC Initialization Test"
    print_separator
}

proc print_test_result {test_id test_name result} {
    set status_text [expr {$result == 1 ? "PASS" : "FAIL"}]
    set status_mark [expr {$result == 1 ? "✓" : "✗"}]
    puts [format "  Test %d: %-40s %s %s" $test_id $test_name $status_mark $status_text]
}

proc print_summary {passed total} {
    print_separator
    puts [format "Summary: %d/%d tests passed (%.1f%%)" $passed $total [expr {$total > 0 ? ($passed * 100.0) / $total : 0.0}]]
    print_separator
}

# =============================================================================
# Main Test Execution
# =============================================================================

proc run_test {} {
    global TEST_STATUS_ADDR TEST_COUNT_ADDR TEST_RESULTS_ADDR MAX_FRAMES
    global STATUS_IN_PROGRESS STATUS_ALL_PASSED STATUS_FAILED
    global test_names debug_log
    
    puts $debug_log "=== run_test called ==="
    flush $debug_log
    
    # Check if Init was entered
    set entry_marker [read_byte 0xF200]
    puts $debug_log "Entry marker at F200: [format %02X $entry_marker] (should be 42 if Init executed)"
    flush $debug_log
    
    print_test_header
    puts "Waiting for test completion..."
    puts ""
    
    # Debug: Check PC register to see if ROM is executing
    set pc_value [reg PC]
    puts "DEBUG: PC register = $[format %04X $pc_value]"
    puts $debug_log "PC register: [format %04X $pc_value]"
    flush $debug_log
    
    # Debug: Check initial memory state
    set initial_status [read_byte $TEST_STATUS_ADDR]
    puts "DEBUG: Initial test status at $[format %04X $TEST_STATUS_ADDR] = $[format %02X $initial_status]"
    puts $debug_log "Initial status: [format %02X $initial_status]"
    flush $debug_log
    puts ""
    
    # Wait for test to complete or timeout
    set frame 0
    set test_complete 0
    
    while {$frame < $MAX_FRAMES} {
        # Check test status
        set status [read_byte $TEST_STATUS_ADDR]
        
        # Debug output every 60 frames (1 second)
        if {$frame % 60 == 0} {
            puts "DEBUG: Frame $frame, status = $[format %02X $status]"
            puts $debug_log "Frame $frame, status = [format %02X $status]"
            flush $debug_log
        }
        
        if {$status != $STATUS_IN_PROGRESS} {
            set test_complete 1
            puts $debug_log "Test complete at frame $frame"
            flush $debug_log
            break
        }
        
        # Wait one frame (advance emulation)
        after frame {set frame_done 1}
        vwait frame_done
        incr frame
    }
    
    # Check if test completed
    if {!$test_complete} {
        puts "ERROR: Test timeout after $MAX_FRAMES frames"
        puts ""
        print_separator
        exit 1
    }
    
    # Read test results
    set status [read_byte $TEST_STATUS_ADDR]
    set test_count [read_byte $TEST_COUNT_ADDR]
    
    puts "Test completed after $frame frames"
    puts ""
    
    # Debug: Show raw test results
    puts $debug_log "Test count: $test_count"
    for {set i 0} {$i < 5} {incr i} {
        set result [read_byte [expr {$TEST_RESULTS_ADDR + $i}]]
        puts $debug_log "  Test $i result: [format %02X $result]"
    }
    flush $debug_log
    
    # Print individual test results
    set passed_count 0
    for {set i 0} {$i < $test_count} {incr i} {
        set result [read_byte [expr {$TEST_RESULTS_ADDR + $i}]]
        set test_name [lindex $test_names $i]
        
        if {$test_name eq ""} {
            set test_name "Unknown test"
        }
        
        print_test_result $i $test_name $result
        
        if {$result == 1} {
            incr passed_count
        }
    }
    
    puts ""
    print_summary $passed_count $test_count
    
    # Close debug log
    puts $debug_log "Test finished. Exit code: [expr {$status == $STATUS_ALL_PASSED ? 0 : 1}]"
    close $debug_log
    
    # Exit with appropriate code
    if {$status == $STATUS_ALL_PASSED} {
        exit 0
    } else {
        exit 1
    }
}

# =============================================================================
# Script Entry Point
# =============================================================================

# Read the ROM file to get the Init address
set rom_file "tests/build/test-scc-init.rom"
set fp [open $rom_file rb]

# Read ROM header bytes
seek $fp 0
set sig1 [read $fp 1]
set sig2 [read $fp 1]
set init_low [read $fp 1]
set init_high [read $fp 1]
close $fp

# Convert bytes to values
binary scan $sig1 cu sig1_val
binary scan $sig2 cu sig2_val
binary scan $init_low cu init_low_val
binary scan $init_high cu init_high_val

# Calculate init address (little-endian)
set init_addr [expr {$init_low_val + ($init_high_val * 256)}]

# Open debug log file
set debug_log [open "tests/reports/debug.log" w]
puts $debug_log "Test started"
puts $debug_log "ROM signature: [format {%02X %02X} $sig1_val $sig2_val]"
puts $debug_log "ROM Init address from file: [format %04X $init_addr]"
flush $debug_log

# Set breakpoint at ROM init address with a callback
debug set_bp $init_addr {} {
    puts $debug_log "Breakpoint hit at [format %04X [reg PC]]!"
    flush $debug_log
    
    # Remove the breakpoint so we don't hit it again
    debug remove_bp $init_addr
    
    puts $debug_log "ROM Init executing, continuing..."
    flush $debug_log
    
    # Wait a moment for ROM to initialize, then start testing
    after time 0.5 {
        puts $debug_log "Starting test execution..."
        flush $debug_log
        run_test
    }
}

puts $debug_log "Breakpoint set at [format %04X $init_addr]"
flush $debug_log

# Wait for emulator to boot and hit the breakpoint
after boot {
    puts $debug_log "Boot complete, waiting for ROM Init to be called..."
    flush $debug_log
}
