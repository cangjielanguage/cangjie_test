// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#include <stdint.h>
#include <stdio.h>

void __cj_sanitizer_weak_hook_memcmp(const void* left, const void* right, uint32_t size)
{
    (void)left;
    (void)right;
    printf("MEMCMP:%u\n", size);
    fflush(stdout);
}

void __cj_sanitizer_weak_hook_strncmp(const void* left, const void* right, uint32_t size)
{
    (void)left;
    (void)right;
    printf("STRNCMP:%u\n", size);
    fflush(stdout);
}
