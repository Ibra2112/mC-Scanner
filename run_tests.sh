#!/bin/bash

# Simple test runner for mC Scanner
# Usage: ./run_tests.sh [test_file.mC]

echo "=== Compiling Scanner ==="
make clean > /dev/null 2>&1
make > /dev/null 2>&1

if [ $? -ne 0 ]; then
    echo "ERROR: Compilation failed!"
    exit 1
fi

echo "✓ Compilation successful"
echo ""

if [ $# -eq 0 ]; then
    # Run all test cases
    echo "=== Running All Test Cases ==="
    echo ""
    
    for test in test*.mC; do
        if [ -f "$test" ]; then
            echo "--- $test ---"
            ./obj/scanner "$test"
            echo ""
        fi
    done
else
    # Run specific test file
    echo "=== Running: $1 ==="
    ./obj/scanner "$1"
fi
