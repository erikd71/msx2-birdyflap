#!/usr/bin/env python3
"""
=============================================================================
run_tests.py - MSX Test Harness
=============================================================================
Automated test runner for MSX test ROMs using OpenMSX.

This script:
1. Builds all test ROMs
2. Runs each test in OpenMSX with its corresponding Tcl script
3. Collects and reports test results
4. Generates a test report

Usage:
    python tests/run_tests.py

Exit Codes:
    0 - All tests passed
    1 - One or more tests failed
    2 - Build error
=============================================================================
"""

import subprocess
import sys
import os
from pathlib import Path
from datetime import datetime


class TestConfig:
    """Configuration for a single test."""
    def __init__(self, name, rom_file, script_file):
        self.name = name
        self.rom_file = rom_file
        self.script_file = script_file


class TestResult:
    """Result from running a single test."""
    def __init__(self, config, passed, output):
        self.config = config
        self.passed = passed
        self.output = output


class TestHarness:
    """Main test harness for running MSX tests."""
    
    def __init__(self):
        self.project_root = Path(__file__).parent.parent
        self.tests_dir = self.project_root / "tests"
        self.build_dir = self.tests_dir / "build"
        self.reports_dir = self.tests_dir / "reports"
        
        # Define all tests
        self.tests = [
            TestConfig(
                name="SCC Initialization",
                rom_file=self.build_dir / "test-scc-init.rom",
                script_file=self.tests_dir / "scripts" / "test-scc-init.tcl"
            ),
        ]
    
    def build_tests(self):
        """Build all test ROMs."""
        print("=" * 70)
        print("Building Test ROMs")
        print("=" * 70)
        
        build_script = self.tests_dir / "build_tests.bat"
        
        try:
            result = subprocess.run(
                [str(build_script)],
                cwd=str(self.project_root),
                capture_output=True,
                text=True,
                shell=True
            )
            
            print(result.stdout)
            
            if result.returncode != 0:
                print(f"ERROR: Build failed with exit code {result.returncode}")
                print(result.stderr)
                return False
            
            return True
            
        except Exception as e:
            print(f"ERROR: Failed to run build script: {e}")
            return False
    
    def run_test(self, config):
        """Run a single test in OpenMSX."""
        print(f"\nRunning test: {config.name}")
        print("-" * 70)
        
        # Check if ROM exists
        if not config.rom_file.exists():
            print(f"ERROR: ROM file not found: {config.rom_file}")
            return TestResult(config, False, "ROM file not found")
        
        # Check if script exists
        if not config.script_file.exists():
            print(f"ERROR: Script file not found: {config.script_file}")
            return TestResult(config, False, "Script file not found")
        
        # Build OpenMSX command - use same path as tasks.json
        # From project root, openmsx is at ../openmsx
        openmsx_exe = self.project_root.parent / "openmsx.exe"
        
        # Check if OpenMSX exists
        if not openmsx_exe.exists():
            print(f"ERROR: OpenMSX not found at: {openmsx_exe}")
            print(f"Looking for: {openmsx_exe.absolute()}")
            return TestResult(config, False, f"OpenMSX not found: {openmsx_exe}")
        
        cmd = [
            str(openmsx_exe),
            "-extb", "scc",
            "-carta", str(config.rom_file),
            "-script", str(config.script_file)
        ]
        
        print(f"Command: {' '.join(cmd)}")
        print(f"Working directory: {self.project_root}")
        print("")
        
        try:
            # Run OpenMSX
            result = subprocess.run(
                cmd,
                cwd=str(self.project_root),
                capture_output=True,
                text=True,
                timeout=15  # 15 second timeout (test should complete in <5s)
            )
            
            output = result.stdout + result.stderr
            print(output)
            
            passed = result.returncode == 0
            
            return TestResult(config, passed, output)
            
        except subprocess.TimeoutExpired:
            error_msg = "ERROR: Test timeout (15 seconds)"
            print(error_msg)
            return TestResult(config, False, error_msg)
            
        except Exception as e:
            error_msg = f"ERROR: Failed to run test: {e}"
            print(error_msg)
            return TestResult(config, False, error_msg)
    
    def run_all_tests(self):
        """Run all tests and collect results."""
        results = []
        
        print("\n")
        print("=" * 70)
        print("Running Tests")
        print("=" * 70)
        
        for test_config in self.tests:
            result = self.run_test(test_config)
            results.append(result)
        
        return results
    
    def generate_report(self, results):
        """Generate and save test report."""
        # Create reports directory if it doesn't exist
        self.reports_dir.mkdir(exist_ok=True)
        
        # Generate timestamp
        timestamp = datetime.now().strftime("%Y%m%d-%H%M%S")
        report_file = self.reports_dir / f"test-report-{timestamp}.txt"
        
        # Build report content
        lines = []
        lines.append("=" * 70)
        lines.append("MSX Test Report")
        lines.append("=" * 70)
        lines.append(f"Date: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
        lines.append("")
        
        # Individual test results
        passed_count = 0
        for result in results:
            lines.append(f"Test: {result.config.name}")
            lines.append(f"Status: {'PASSED' if result.passed else 'FAILED'}")
            lines.append("")
            
            if result.passed:
                passed_count += 1
        
        # Summary
        total_count = len(results)
        pass_rate = (passed_count / total_count * 100) if total_count > 0 else 0
        
        lines.append("=" * 70)
        lines.append("Summary")
        lines.append("=" * 70)
        lines.append(f"Total Tests: {total_count}")
        lines.append(f"Passed: {passed_count}")
        lines.append(f"Failed: {total_count - passed_count}")
        lines.append(f"Pass Rate: {pass_rate:.1f}%")
        lines.append("=" * 70)
        
        # Write report to file
        report_content = "\n".join(lines)
        report_file.write_text(report_content)
        
        # Print summary
        print("\n")
        print("=" * 70)
        print("Test Summary")
        print("=" * 70)
        print(f"Total Tests: {total_count}")
        print(f"Passed: {passed_count}")
        print(f"Failed: {total_count - passed_count}")
        print(f"Pass Rate: {pass_rate:.1f}%")
        print("=" * 70)
        print(f"\nReport saved to: {report_file}")
        print("")
        
        return passed_count == total_count
    
    def run(self):
        """Main entry point for test harness."""
        # Step 1: Build test ROMs
        if not self.build_tests():
            print("\nBuild failed. Exiting.")
            return 2
        
        # Step 2: Run all tests
        results = self.run_all_tests()
        
        # Step 3: Generate report
        all_passed = self.generate_report(results)
        
        # Return appropriate exit code
        return 0 if all_passed else 1


def main():
    """Script entry point."""
    harness = TestHarness()
    exit_code = harness.run()
    sys.exit(exit_code)


if __name__ == "__main__":
    main()
