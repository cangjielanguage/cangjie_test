// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

enum { GUARDS, COUNTERS, FLAGS, KIND_COUNT, MAX_BUFFERS = 16 };
struct Buffer {
    void *data;
    uint64_t size;
    bool used;
};
static struct Buffer buffers[KIND_COUNT][MAX_BUFFERS];
static unsigned counts[KIND_COUNT];
static unsigned errors;

static void *newBuffer(unsigned kind, uint64_t count, size_t elementSize)
{
    void *data = calloc(count ? (size_t)count : 1, elementSize);
    if (!data) {
        abort();
    }
    unsigned index = counts[kind]++;
    if (index < MAX_BUFFERS) {
        buffers[kind][index] = (struct Buffer){data, count, false};
    } else {
        ++errors;
    }
    return data;
}

uint32_t *__cj_sancov_pc_guard_ctor(uint64_t count) { return newBuffer(GUARDS, count, sizeof(uint32_t)); }
uint8_t *__cj_sancov_8bit_counters_ctor(uint64_t count) { return newBuffer(COUNTERS, count, sizeof(uint8_t)); }
bool *__cj_sancov_bool_flag_ctor(uint64_t count) { return newBuffer(FLAGS, count, sizeof(bool)); }

void __sanitizer_cov_trace_pc_guard(uint32_t *guard)
{
    uintptr_t address = (uintptr_t)guard;
    for (unsigned i = 0; i < counts[GUARDS] && i < MAX_BUFFERS; ++i) {
        struct Buffer *buffer = &buffers[GUARDS][i];
        uintptr_t base = (uintptr_t)buffer->data;
        if (address >= base && address - base < buffer->size * sizeof(uint32_t)) {
            buffer->used = true;
            return;
        }
    }
    ++errors;
}

int64_t finishCoverageGlobals(int64_t result)
{
    unsigned activeKinds = 0;
    const char *name = "none";
    for (unsigned kind = 0; kind < KIND_COUNT; ++kind) {
        if (!counts[kind]) {
            continue;
        }
        ++activeKinds;
        name = kind == GUARDS ? "guard" : (kind == COUNTERS ? "counter" : "flag");
        if (counts[kind] != 3) {
            ++errors;
        }
        for (unsigned i = 0; i < counts[kind] && i < MAX_BUFFERS; ++i) {
            struct Buffer *buffer = &buffers[kind][i];
            if (kind != GUARDS) {
                const uint8_t *bytes = buffer->data;
                for (uint64_t j = 0; j < buffer->size; ++j) {
                    buffer->used |= bytes[j] != 0;
                }
            }
            if (!buffer->used) {
                ++errors;
            }
        }
    }
    if (errors || activeKinds != 1 || result != 23) {
        printf("FAIL: kinds=%u errors=%u\n", activeKinds, errors);
        return 1;
    }
    printf("OK: %s buffers=3\n", name);
    return 0;
}
