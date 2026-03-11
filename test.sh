#!/usr/bin/env bash
# Usage: ./test.sh [base_url]
# Default base URL: http://localhost:8000

BASE="${1:-http://localhost:8000}"
PASS=0
FAIL=0

check() {
    local desc="$1"
    local expected="$2"
    local actual="$3"
    if echo "$actual" | grep -q "$expected"; then
        echo "[PASS] $desc"
        ((PASS++))
    else
        echo "[FAIL] $desc"
        echo "       expected to find: $expected"
        echo "       got:              $actual"
        ((FAIL++))
    fi
}

echo "=== C.A.C.C.A curl tests ==="
echo "Target: $BASE"
echo ""

# ────────────────────────────────────────────
# ROOM 1 – aula1
# ────────────────────────────────────────────
echo "-- aula1: /entry --"
RES=$(curl -s -X POST "$BASE/entry?room=aula1")
check "aula1 entry #1 → action=entry"       '"action":"entry"'   "$RES"
check "aula1 entry #1 → room=aula1"         '"room":"aula1"'     "$RES"
check "aula1 entry #1 → total=1"            '"updated_total":1'  "$RES"

RES=$(curl -s -X POST "$BASE/entry?room=aula1")
check "aula1 entry #2 → total=2"            '"updated_total":2'  "$RES"

RES=$(curl -s -X POST "$BASE/entry?room=aula1")
check "aula1 entry #3 → total=3"            '"updated_total":3'  "$RES"

echo ""
echo "-- aula1: /exit --"
RES=$(curl -s -X POST "$BASE/exit?room=aula1")
check "aula1 exit #1 → action=exit"         '"action":"exit"'    "$RES"
check "aula1 exit #1 → total=2"             '"updated_total":2'  "$RES"

RES=$(curl -s -X POST "$BASE/exit?room=aula1")
check "aula1 exit #2 → total=1"             '"updated_total":1'  "$RES"

echo ""
echo "-- aula1: GET / --"
RES=$(curl -s "$BASE/?room=aula1")
check "aula1 GET → room=aula1"              '"room":"aula1"'     "$RES"
check "aula1 GET → current_people=1"        '"current_people":1' "$RES"

# ────────────────────────────────────────────
# ROOM 2 – aula2
# ────────────────────────────────────────────
echo ""
echo "-- aula2: /entry --"
RES=$(curl -s -X POST "$BASE/entry?room=aula2")
check "aula2 entry #1 → action=entry"       '"action":"entry"'   "$RES"
check "aula2 entry #1 → room=aula2"         '"room":"aula2"'     "$RES"
check "aula2 entry #1 → total=1"            '"updated_total":1'  "$RES"

RES=$(curl -s -X POST "$BASE/entry?room=aula2")
check "aula2 entry #2 → total=2"            '"updated_total":2'  "$RES"

echo ""
echo "-- aula2: /exit --"
RES=$(curl -s -X POST "$BASE/exit?room=aula2")
check "aula2 exit → total=1"                '"updated_total":1'  "$RES"

RES=$(curl -s -X POST "$BASE/exit?room=aula2")
check "aula2 exit → total=0"                '"updated_total":0'  "$RES"

RES=$(curl -s -X POST "$BASE/exit?room=aula2")
check "aula2 exit does not go below 0"      '"updated_total":0'  "$RES"

echo ""
echo "-- aula2: GET / --"
RES=$(curl -s "$BASE/?room=aula2")
check "aula2 GET → current_people=0"        '"current_people":0' "$RES"

# ────────────────────────────────────────────
# Rooms are independent
# ────────────────────────────────────────────
echo ""
echo "-- independence check --"
RES_A=$(curl -s "$BASE/?room=aula1")
RES_B=$(curl -s "$BASE/?room=aula2")
check "aula1 still has 1 person"            '"current_people":1' "$RES_A"
check "aula2 still has 0 people"            '"current_people":0' "$RES_B"

# ────────────────────────────────────────────
# GET /rooms lists both rooms
# ────────────────────────────────────────────
echo ""
echo "-- GET /rooms --"
RES=$(curl -s "$BASE/rooms")
check "/rooms contains aula1"               '"room":"aula1"'     "$RES"
check "/rooms contains aula2"               '"room":"aula2"'     "$RES"
check "/rooms has rooms key"                '"rooms"'            "$RES"

# ────────────────────────────────────────────
# Summary
# ────────────────────────────────────────────
echo ""
echo "==========================="
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
