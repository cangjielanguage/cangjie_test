// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>

static uint64_t current;
static unsigned completed;
static unsigned calls;
static unsigned errors;
static bool active;

uint8_t comparisonInput8(uint64_t which) { return which == 0 ? 10 : 20; }
uint16_t comparisonInput16(uint64_t which) { return which == 0 ? 10 : 20; }
uint32_t comparisonInput32(uint64_t which) { return which == 0 ? 10 : 20; }
uint64_t comparisonInput64(uint64_t which) { return which == 0 ? 10 : 20; }
int8_t comparisonSignedInput(uint64_t which) { return which == 0 ? -10 : 20; }

void beginComparison(uint64_t which)
{
    if (active || which != completed || which >= 16) {
        ++errors;
    }
    current = which;
    calls = 0;
    active = true;
}

static void recordComparison(bool constant, unsigned width, uint64_t first, uint64_t second)
{
    if (!active) {
        return;
    }
    ++calls;
    bool expectConstant = current < 15 && current % 3 != 0;
    unsigned expectWidth = current < 12 ? 1u << (current / 3) : (current == 15 ? 8 : 1);
    uint64_t expectFirst = expectConstant ? 7 : 10;
    uint64_t expectSecond = expectConstant ? 10 : 20;
    if (current >= 12 && current < 15) {
        expectFirst = expectConstant ? UINT8_MAX : (uint8_t)-10;
        expectSecond = expectConstant ? (uint8_t)-10 : 20;
    }
    if (constant != expectConstant || width != expectWidth ||
        first != expectFirst || second != expectSecond) {
        ++errors;
    }
}

#define COMPARE_HOOKS(type, width) \
    void __sanitizer_cov_trace_cmp##width(type a, type b) { recordComparison(false, width, a, b); } \
    void __sanitizer_cov_trace_const_cmp##width(type a, type b) { recordComparison(true, width, a, b); }

COMPARE_HOOKS(uint8_t, 1)
COMPARE_HOOKS(uint16_t, 2)
COMPARE_HOOKS(uint32_t, 4)
COMPARE_HOOKS(uint64_t, 8)

void __sanitizer_cov_trace_switch(uint64_t value, uint64_t *cases)
{
    (void)value;
    (void)cases;
}

void checkComparison(bool result)
{
    bool expected = current < 12 ? current % 3 != 1 : current != 14;
    if (!active || calls != 1 || result != expected) {
        ++errors;
    }
    active = false;
    ++completed;
}

int64_t finishComparisons(void)
{
    if (errors != 0 || completed != 16 || active) {
        printf("FAIL: comparisons=%u errors=%u\n", completed, errors);
        return 1;
    }
    puts("OK: runtime and constant comparisons");
    return 0;
}
