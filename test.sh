#!/bin/bash
set -euo pipefail

TESTFILE="test.txt"
CCWC="./ccwc"
pass=0
fail=0

check() {
    local description="$1"
    local expected="$2"
    local actual="$3"

    if [ "$expected" = "$actual" ]; then
        echo "PASS: $description"
        pass=$((pass + 1))
    else
        echo "FAIL: $description"
        echo "  Expected: '$expected'"
        echo "  Actual:   '$actual'"
        fail=$((fail + 1))
    fi
}

if [ ! -f "$TESTFILE" ]; then
    echo "ERROR: $TESTFILE not found in current directory"
    exit 1
fi

echo "Building..."
make build
echo ""
echo "=== Running ccwc tests ==="
echo ""

# Step 1: -c byte count
exp=$( wc -c "$TESTFILE" | awk '{print $1}')
act=$($CCWC -c "$TESTFILE" | awk '{print $1}')
check "Step 1: -c byte count (expected $exp)" "$exp" "$act"

# Step 2: -l line count
exp=$(wc -l "$TESTFILE" | awk '{print $1}')
act=$($CCWC -l "$TESTFILE" | awk '{print $1}')
check "Step 2: -l line count (expected $exp)" "$exp" "$act"

# Step 3: -w word count
exp=$(wc -w "$TESTFILE" | awk '{print $1}')
act=$($CCWC -w "$TESTFILE" | awk '{print $1}')
check "Step 3: -w word count (expected $exp)" "$exp" "$act"

# Step 4: -m character count
exp=$(wc -m "$TESTFILE" | awk '{print $1}')
act=$($CCWC -m "$TESTFILE" | awk '{print $1}')
check "Step 4: -m character count (expected $exp)" "$exp" "$act"

# Step 5: no flags → lines words bytes (compare each number independently)
exp_l=$(wc -l "$TESTFILE" | awk '{print $1}')
exp_w=$(wc -w "$TESTFILE" | awk '{print $1}')
exp_c=$(wc -c "$TESTFILE" | awk '{print $1}')
act_l=$($CCWC "$TESTFILE" | awk '{print $1}')
act_w=$($CCWC "$TESTFILE" | awk '{print $2}')
act_c=$($CCWC "$TESTFILE" | awk '{print $3}')
act_f=$($CCWC "$TESTFILE" | awk '{print $4}')
check "Step 5: no flags - lines (expected $exp_l)"    "$exp_l"    "$act_l"
check "Step 5: no flags - words (expected $exp_w)"    "$exp_w"    "$act_w"
check "Step 5: no flags - bytes (expected $exp_c)"    "$exp_c"    "$act_c"
check "Step 5: no flags - filename (expected $TESTFILE)" "$TESTFILE" "$act_f"

# Final: stdin piping
exp=$(cat "$TESTFILE" | wc -l | awk '{print $1}')
act=$(cat "$TESTFILE" | $CCWC -l | awk '{print $1}')
check "Final: stdin piping (cat $TESTFILE | ccwc -l, expected $exp)" "$exp" "$act"

echo ""
echo "=== Results: $pass passed, $fail failed ==="
[ "$fail" -eq 0 ] && exit 0 || exit 1
