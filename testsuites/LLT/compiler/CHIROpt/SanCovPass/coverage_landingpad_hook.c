// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#include <stdint.h>
#include <stdlib.h>

static uint64_t hits;

void* __cj_sancov_pc_guard_ctor(uint64_t count)
{
    return calloc((size_t)count, sizeof(uint32_t));
}

void __sanitizer_cov_trace_pc_guard(uint32_t* guard)
{
    (void)guard;
    ++hits;
}

uint64_t guardHits(void)
{
    return hits;
}
