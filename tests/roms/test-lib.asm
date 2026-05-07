; =============================================================================
; test-lib.asm - Shared Test Utilities
; =============================================================================
; Common macros, constants, and utilities for MSX test ROMs
; 
; Memory Layout:
;   $F000-$F0FD: Individual test results (0=fail, 1=pass, $FF=not run)
;   $F0FE: Test count (how many tests executed)
;   $F0FF: Overall status (0=failed, 1=all passed, $FF=in progress)
; =============================================================================

; Test result memory locations
TEST_RESULTS        equ $F000       ; Start of test results array
TEST_COUNT          equ $F0FE       ; Number of tests executed
TEST_STATUS         equ $F0FF       ; Overall test status

; Test status values
TEST_NOT_RUN        equ $FF         ; Test hasn't been executed yet
TEST_FAIL           equ $00         ; Test failed
TEST_PASS           equ $01         ; Test passed

; Overall status values
STATUS_IN_PROGRESS  equ $FF         ; Tests are running
STATUS_FAILED       equ $00         ; At least one test failed
STATUS_ALL_PASSED   equ $01         ; All tests passed

; =============================================================================
; Test Framework Functions
; =============================================================================

; -----------------------------------------------------------------------------
; Function: Test_Init
; Initialize test framework (call at start of test ROM)
; Clears all test results to TEST_NOT_RUN, sets status to IN_PROGRESS
; Inputs: None
; Outputs: None
; Modifies: A, BC, HL
; -----------------------------------------------------------------------------
Test_Init:
    ; Clear test results area
    ld hl, TEST_RESULTS
    ld bc, $00FF                ; 255 bytes
    ld a, TEST_NOT_RUN
.clear_loop:
    ld (hl), a
    inc hl
    dec bc
    ld a, b
    or c
    jr nz, .clear_loop
    
    ; Set status to in progress
    ld a, STATUS_IN_PROGRESS
    ld (TEST_STATUS), a
    
    ; Initialize test counter
    xor a
    ld (TEST_COUNT), a
    ret

; -----------------------------------------------------------------------------
; Function: Test_Mark_Pass
; Mark a test as passed
; Inputs: A = test ID (0-253)
; Outputs: None
; Modifies: A, BC, HL
; -----------------------------------------------------------------------------
Test_Mark_Pass:
    ; Store test ID
    ld hl, TEST_RESULTS
    ld c, a
    ld b, 0
    add hl, bc
    
    ; Mark as passed
    ld a, TEST_PASS
    ld (hl), a
    
    ; Increment test count
    ld a, (TEST_COUNT)
    inc a
    ld (TEST_COUNT), a
    ret

; -----------------------------------------------------------------------------
; Function: Test_Mark_Fail
; Mark a test as failed
; Inputs: A = test ID (0-253)
; Outputs: None
; Modifies: A, BC, HL
; -----------------------------------------------------------------------------
Test_Mark_Fail:
    ; Store test ID
    ld hl, TEST_RESULTS
    ld c, a
    ld b, 0
    add hl, bc
    
    ; Mark as failed
    ld a, TEST_FAIL
    ld (hl), a
    
    ; Increment test count
    ld a, (TEST_COUNT)
    inc a
    ld (TEST_COUNT), a
    ret

; -----------------------------------------------------------------------------
; Function: Test_Complete
; Mark all tests as complete
; Scans all test results and sets overall status
; Inputs: None
; Outputs: None
; Modifies: A, B, C, HL
; -----------------------------------------------------------------------------
Test_Complete:
    ; Scan all test results to determine overall status
    ld hl, TEST_RESULTS
    ld a, (TEST_COUNT)
    ld b, a                     ; B = number of tests to check
    or a
    jr z, .no_tests             ; If no tests ran, mark as failed
    
    ld a, STATUS_ALL_PASSED     ; Assume all passed
    
.check_loop:
    ld c, (hl)                  ; Load test result
    ld a, c
    cp TEST_PASS
    jr z, .next                 ; If pass, continue
    
    ; Test failed or not run
    ld a, STATUS_FAILED
    jr .done
    
.next:
    inc hl
    djnz .check_loop
    
    ld a, STATUS_ALL_PASSED     ; All tests passed
    jr .done
    
.no_tests:
    ld a, STATUS_FAILED         ; No tests = fail
    
.done:
    ld (TEST_STATUS), a
    ret

; -----------------------------------------------------------------------------
; Function: Test_Halt
; Infinite loop to halt test execution (allows Tcl script to read results)
; Inputs: None
; Outputs: Never returns
; -----------------------------------------------------------------------------
Test_Halt:
.halt_loop:
    jr .halt_loop               ; Loop forever
