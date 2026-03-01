# ccwc — Unix `wc` clone in Java

A Java implementation of the Unix `wc` (word count) command, built as part of the [Coding Challenges](https://codingchallenges.fyi/challenges/challenge-wc) series.

---

## What it does

`ccwc` reads a file (or stdin) and counts:

| Flag | What it counts |
|------|---------------|
| `-c` | Bytes |
| `-l` | Lines (newline characters) |
| `-w` | Words (whitespace-delimited tokens) |
| `-m` | Characters (multibyte-aware, uses system locale) |
| *(none)* | Lines, words, and bytes — same as `-l -w -c` |

Output format matches BSD `wc`: numbers are right-aligned in a fixed-width field, followed by the filename when reading from a file.

---

## Project structure

```
.
├── Ccwc.java    # Main Java source — all logic lives here
├── ccwc         # Shell wrapper — compiles to nothing; just calls `java -cp <dir> Ccwc`
├── Makefile     # build / install / clean targets
├── test.sh      # Validation script that compares output against real wc
└── test.txt     # Sample input file used by tests
```

### Ccwc.java

- Parses CLI flags and an optional filename from `args[]`.
- Reads all bytes at once via `Files.readAllBytes()` (file) or `System.in.readAllBytes()` (stdin).
- Computes each requested count from the byte array:
  - **`-c`** — `bytes.length`
  - **`-l`** — counts `\n` bytes
  - **`-w`** — decodes to String, trims, splits on `\s+`
  - **`-m`** — decodes with `Charset.defaultCharset()` and counts `String.length()`
- Formats output with a right-aligned field width (minimum 7, matching BSD `wc`).

### ccwc (shell wrapper)

Resolves its own real location (following symlinks) so `SCRIPT_DIR` is always the directory containing `Ccwc.class`, then calls:

```bash
exec java -cp "$SCRIPT_DIR" Ccwc "$@"
```

This makes it work correctly whether run from the project directory or installed to `/usr/local/bin`.

---

## Setup

### Prerequisites

- Java 11 or later (`java` and `javac` on your PATH)
- `make`

### 1. Clone / download the project

```bash
cd path/to/wc
```

### 2. Build

```bash
make build
```

This compiles `Ccwc.java` → `Ccwc.class` and ensures the `ccwc` script is executable.

### 3. Run locally

```bash
./ccwc -l test.txt
./ccwc -c test.txt
./ccwc -w test.txt
./ccwc -m test.txt
./ccwc test.txt          # default: lines words bytes
cat test.txt | ./ccwc -l # stdin
```

### 4. Install system-wide (optional)

Copies both `Ccwc.class` and the `ccwc` script to `/usr/local/bin`:

```bash
sudo make install
```

After installing you can run `ccwc` from anywhere:

```bash
ccwc -l test.txt
```

### 5. Clean build artifacts

```bash
make clean
```

---

## Running the tests

`test.sh` runs each flag against `test.txt`, compares the output to real `wc`, and reports pass/fail:

```bash
bash test.sh
```

Expected output (all passing):

```
Building...
javac Ccwc.java

=== Running ccwc tests ===

PASS: Step 1: -c byte count (expected 342190)
PASS: Step 2: -l line count (expected 7145)
PASS: Step 3: -w word count (expected 58164)
PASS: Step 4: -m character count (expected 339292)
PASS: Step 5: no flags - lines (expected 7145)
PASS: Step 5: no flags - words (expected 58164)
PASS: Step 5: no flags - bytes (expected 342190)
PASS: Step 5: no flags - filename (expected test.txt)
PASS: Final: stdin piping (cat test.txt | ccwc -l, expected 7145)

=== Results: 9 passed, 0 failed ===
```

*(Exact numbers depend on your `test.txt`.)*
