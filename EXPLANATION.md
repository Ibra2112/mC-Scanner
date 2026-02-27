# Understanding "Convenience Script" vs "Manual"

## What is a "Convenience Script"?

A **convenience script** is just a file that contains commands you could type yourself. It saves you from typing the same commands over and over.

## Example: What `run_tests.sh` Does

When you run:
```bash
./run_tests.sh
```

The script **automatically runs these commands for you**:

```bash
make clean          # Clean old build files
make                # Compile the scanner
./obj/scanner test0.mC   # Run test 0
./obj/scanner test1.mC   # Run test 1
./obj/scanner test2.mC   # Run test 2
```

## Doing It "Manually" Means...

Instead of using the script, you can **type each command yourself**:

```bash
# Step 1: Clean and compile
make clean
make

# Step 2: Run each test one by one
./obj/scanner test0.mC
./obj/scanner test1.mC
./obj/scanner test2.mC
```

## The Difference

**Using the script:**
- Type ONE command: `./run_tests.sh`
- Script does everything automatically
- Faster, less typing

**Doing it manually:**
- Type EACH command yourself
- More control (you can skip steps, modify commands)
- More typing, but you see exactly what's happening

## Real-World Analogy

Think of it like:
- **Script** = Pressing one button on a coffee maker that makes coffee automatically
- **Manual** = Grinding beans, measuring water, pressing buttons yourself

Both make coffee, but one is faster!

## Which Should You Use?

**Use the script (`./run_tests.sh`) when:**
- You want to quickly test everything
- You're running the same tests repeatedly

**Do it manually when:**
- You want to test just ONE file
- You want to see exactly what each command does
- You're learning how it works
- You want more control

## Example: Manual Testing

Let's say you only want to test ONE file:

**With script:**
```bash
./run_tests.sh test0.mC    # Still runs all tests
```

**Manually:**
```bash
make clean
make
./obj/scanner test0.mC     # Only tests test0.mC
```

## Bottom Line

The script is just a **time-saver**. It doesn't do anything special - it just runs commands you could type yourself. Both methods produce the same results!
