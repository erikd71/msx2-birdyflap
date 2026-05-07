@echo off
REM =============================================================================
REM build_tests.bat - Build all test ROMs
REM =============================================================================
REM Assembles all test ROM source files into the tests/build directory
REM
REM Usage: build_tests.bat
REM =============================================================================

echo Building test ROMs...
echo.

REM Create build directory if it doesn't exist
if not exist "tests\build" mkdir "tests\build"

REM Build test-scc-init.rom
echo Building test-scc-init.rom...
java -jar tools\glass-0.6.jar -I src -I tests\roms tests\roms\test-scc-init.asm tests\build\test-scc-init.rom

if errorlevel 1 (
    echo ERROR: Failed to build test-scc-init.rom
    exit /b 1
)

echo.
echo All test ROMs built successfully!
echo Output directory: tests\build\
echo.
