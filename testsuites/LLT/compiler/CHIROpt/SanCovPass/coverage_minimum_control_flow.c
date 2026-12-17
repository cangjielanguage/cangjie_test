// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

static uint64_t slots;
static uint32_t expected_length;
static uint32_t comparisons;
static uint32_t errors;

void* __cj_sancov_pc_guard_ctor(uint64_t count)
{
    slots += count;
    return calloc((size_t)count, sizeof(uint32_t));
}

void* __cj_sancov_8bit_counters_ctor(uint64_t count)
{
    slots += count;
    return calloc((size_t)count, sizeof(uint8_t));
}

void __sanitizer_cov_trace_pc_guard(uint32_t* guard)
{
    (void)guard;
}

void expectComparisonLength(uint32_t length)
{
    expected_length = length;
}

void __cj_sanitizer_weak_hook_memcmp(const void* left, const void* right, uint32_t length)
{
    (void)left;
    (void)right;
    ++comparisons;
    if (length != expected_length) {
        ++errors;
    }
}

int64_t finishCoverageCheck(void)
{
    printf("slots=%llu comparisons=%u errors=%u\n", (unsigned long long)slots, comparisons, errors);
    return errors == 0 ? 0 : 1;
}
