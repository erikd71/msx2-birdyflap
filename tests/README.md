# MSX Test Suite

Automated testing infrastructure for MSX development using OpenMSX.

## Overview

This test suite allows you to:
- Write test ROMs that exercise your MSX code
- Run tests automatically in OpenMSX
- Get clear pass/fail results
- Generate test reports

## Directory Structure

```
tests/
├── roms/               # Test ROM source files (.asm)
├── scripts/            # OpenMSX Tcl control scripts (.tcl)
├── build/              # Compiled test ROMs (.rom) [generated]
├── reports/            # Test reports [generated]
├── build_tests.bat     # Build script for test ROMs
├── run_tests.py        # Python test harness
└── README.md           # This file
```

## Prerequisites

- **Java**: For Glass assembler (already in your project)
- **OpenMSX**: MSX emulator (already installed)
- **Python 3.8+**: For test harness (you have 3.12.6)

## Quick Start

### Run All Tests

From the project root directory:

```bash
python tests/run_tests.py
```

This will:
1. Build all test ROMs
2. Run each test in OpenMSX
3. Display results
4. Generate a test report in `tests/reports/`

### Run a Single Test Manually

```bash
# Step 1: Build the test ROM
tests\build_tests.bat

# Step 2: Run the test in OpenMSX
..\openmsx -extb scc -carta tests\build\test-scc-init.rom -script tests\scripts\test-scc-init.tcl
```

OpenMSX will:
- Load the test ROM
- Execute tests
- Display results
- Exit automatically

## Current Tests

### test-scc-init
Tests SCC module initialization:
- Test 0: SCC_Detect returns success
- Test 1: SCC_Found_Slot contains valid slot number
- Test 2: SCC_Init completes without crashing
- Test 3: Auto-morph Active flags are cleared
- Test 4: Volume registers initialized to zero

## How It Works

### 1. Test ROM (`.asm`)
A minimal MSX ROM that:
- Includes your actual code (e.g., `scc.asm`)
- Runs tests against that code
- Writes results to memory ($F000-$F0FF)
- Halts in infinite loop when complete

### 2. Tcl Script (`.tcl`)
Controls OpenMSX to:
- Load the test ROM
- Monitor test execution
- Read results from memory
- Print pass/fail status
- Exit with appropriate code (0=pass, 1=fail)

### 3. Python Harness (`run_tests.py`)
Orchestrates everything:
- Builds all test ROMs
- Runs each test via OpenMSX + Tcl
- Collects results
- Generates test report

## Test Result Memory Layout

Test ROMs use a standard memory layout:

```
$F000-$F0FD: Individual test results
             (0=fail, 1=pass, $FF=not run)
$F0FE:       Test count (number of tests executed)
$F0FF:       Overall status
             ($FF=in progress, $01=all passed, $00=failed)
```

## Writing New Tests

### Step 1: Create Test ROM

Create `tests/roms/test-myfeature.asm`:

```asm
    output "test-myfeature.rom"
    org $4000

    db "AB"
    dw Init
    dw 0, 0, 0, 0, 0

    include "test-lib.asm"
    include "../src/myfeature.asm"

Init:
    di
    TEST_INIT
    
    call Test_Something
    
    TEST_COMPLETE
    HALT_TEST

Test_Something:
    ; Your test code here
    call My_Function
    ASSERT_EQUAL 0, $42  ; Expect result to be $42
    ret

    ds $8000 - $, $FF
```

### Step 2: Create Tcl Script

Copy and modify `tests/scripts/test-scc-init.tcl`, updating:
- Test names in `test_names` list
- Number of tests

### Step 3: Add to Build Script

Edit `tests/build_tests.bat`, add:

```batch
echo Building test-myfeature.rom...
java -jar tools\glass-0.6.jar -L tests\roms tests\roms\test-myfeature.asm tests\build\test-myfeature.rom
```

### Step 4: Register in Test Harness

Edit `tests/run_tests.py`, add to `self.tests`:

```python
TestConfig(
    name="My Feature",
    rom_file=self.build_dir / "test-myfeature.rom",
    script_file=self.tests_dir / "scripts" / "test-myfeature.tcl"
),
```

### Step 5: Run!

```bash
python tests/run_tests.py
```

## Test Macros

The `test-lib.asm` provides helpful macros:

- `TEST_INIT` - Initialize test framework
- `TEST_PASS test_id` - Mark test as passed
- `TEST_FAIL test_id` - Mark test as failed
- `TEST_COMPLETE` - Finalize all tests
- `HALT_TEST` - Infinite loop (test complete)
- `ASSERT_EQUAL test_id, expected` - Assert A == expected
- `ASSERT_NOT_EQUAL test_id, expected` - Assert A != expected
- `ASSERT_ZERO test_id` - Assert A == 0
- `ASSERT_NOT_ZERO test_id` - Assert A != 0

## Troubleshooting

### "ERROR: ROM file not found"
- Run `tests\build_tests.bat` first
- Check that build succeeded without errors

### "ERROR: Test timeout"
- Test ROM may have infinite loop/hang
- Check test logic
- Increase timeout in Tcl script or Python harness

### "OpenMSX not found"
- Make sure `openmsx.exe` is at `../openmsx.exe` relative to project root
- Or update path in `run_tests.py`

### Tests fail but should pass
- Check test ROM logic
- Add debug output to Tcl script
- Run test manually to inspect OpenMSX console

## Future Enhancements

- [ ] Headless mode (no OpenMSX window)
- [ ] CI/CD integration (GitHub Actions)
- [ ] Code coverage tracking
- [ ] Performance benchmarking
- [ ] More test ROMs (SSP, morphing, etc.)

## Tips

- Keep tests small and focused
- Test one thing per test function
- Use descriptive test names
- Run tests frequently during development
- Add tests when fixing bugs
