# Testing Guide for mC Scanner

## Quick Start

### 1. Compile the Scanner
```bash
make clean
make
```

This will create the scanner executable at `obj/scanner`.

### 2. Run the Scanner

**From stdin:**
```bash
./obj/scanner
```
Then type your input and press Ctrl+D (or Ctrl+Z on Windows) to end input.

**From a file:**
```bash
./obj/scanner input_file.mC
```

**Using echo/pipe:**
```bash
echo "int x = 123;" | ./obj/scanner
```

## Test Cases from Project Specification

### Test Case 0: Keywords
**Input file:** `test0.mC`
```
int int
int
int
int int int
```

**Expected Output:**
```
<KEYWORD, int> : (1:1)
<KEYWORD, int> : (1:5)
<KEYWORD, int> : (2:1)
<KEYWORD, int> : (3:1)
<KEYWORD, int> : (4:1)
<KEYWORD, int> : (4:5)
<KEYWORD, int> : (4:9)
```

**Run:**
```bash
./obj/scanner test0.mC
```

### Test Case 1: Keywords vs Identifiers
**Input file:** `test1.mC`
```
int int
Intmain
```

**Expected Output:**
```
<KEYWORD, int> : (1:1)
<KEYWORD, int> : (1:5)
<ID, Intmain> : (2:1)
```

**Run:**
```bash
./obj/scanner test1.mC
```

### Test Case 2: String Escape Sequences
**Input file:** `test2.mC`
```
" This \" is\\ an \t ok \n string"
printf("Hello world! \t \n \\ \b ");
```

**Expected Output:**
```
<STRING, " This " is\ an 	ok
string"> : (1:1)
<ID, printf> : (2:1)
<PUNCTUATION, (> : (2:7)
<ERROR, Unrecognized escape character in String> : (2:32)
<PUNCTUATION, )> : (2:35)
<PUNCTUATION, ;> : (2:36)
```

**Run:**
```bash
./obj/scanner test2.mC
```

## Creating Your Own Test Files

### Test Integer Constants
Create `test_integers.mC`:
```
0
123
0456
0123
```

Run and verify:
- `0` should be recognized as INTEGER
- `123` should be recognized as INTEGER  
- `0456` and `0123` should produce ERROR (leading zeros)

### Test String Constants
Create `test_strings.mC`:
```
"simple string"
"string with \n newline"
"string with \t tab"
"string with \" quote"
"string with \\ backslash"
"string with \b invalid"
```

Run and verify escape sequences are processed correctly.

### Test Comments
Create `test_comments.mC`:
```
int x; /* single line comment */
/* multi
   line
   comment */
int y;
/* unterminated comment
```

Run and verify comments are ignored and unterminated comments produce errors.

### Test Operators
Create `test_operators.mC`:
```
x <= y
x >= y
x == y
x != y
x++
y--
x && y
x || y
!x
```

Run and verify all operators are recognized correctly.

## Comparing Output

To save output to a file:
```bash
./obj/scanner test0.mC > output.txt
```

To compare with expected output:
```bash
./obj/scanner test0.mC > actual_output.txt
diff actual_output.txt expected_output.txt
```

## Common Test Scenarios

### 1. Test All Token Types
```bash
cat > comprehensive.mC << 'EOF'
int main() {
    int x = 123;
    char c = 'a';
    string s = "hello\nworld";
    if (x <= 100 && x != 0) {
        return 0;
    }
    /* comment */
    return 1;
}
EOF
./obj/scanner comprehensive.mC
```

### 2. Test Error Cases
```bash
cat > errors.mC << 'EOF'
0456          /* leading zero */
"unterminated string
"string with \x invalid"
/* unterminated comment
EOF
./obj/scanner errors.mC
```

### 3. Test Edge Cases
```bash
cat > edges.mC << 'EOF'
int0var        /* identifier starting with digit? */
""             /* empty string */
''             /* empty char? */
0              /* just zero */
EOF
./obj/scanner edges.mC
```


