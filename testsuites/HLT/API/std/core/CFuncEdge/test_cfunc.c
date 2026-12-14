/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

#include <stdint.h>

int32_t cj_add(int32_t a, int32_t b)
{
    return a + b;
}

int64_t cj_neg(int64_t v)
{
    return -v;
}

double cj_mul(double a, double b)
{
    return a * b;
}

float cj_mulf(float a, float b)
{
    return a * b;
}

int32_t cj_zero(void)
{
    return 42;
}

int64_t cj_sum8(int64_t a, int64_t b, int64_t c, int64_t d,
                int64_t e, int64_t f, int64_t g, int64_t h)
{
    return a + b + c + d + e + f + g + h;
}

uint64_t cj_fact(uint32_t n)
{
    uint64_t r = 1;
    for (uint32_t i = 2; i <= n; ++i) {
        r *= i;
    }
    return r;
}

const char* cj_hello(void)
{
    return "hello from C";
}

static int32_t (*g_cb)(int32_t) = 0;

void cj_register(int32_t (*f)(int32_t))
{
    g_cb = f;
}

int32_t cj_callcb(int32_t v)
{
    return g_cb ? g_cb(v) : -1;
}

int64_t cj_ptrval(const int64_t* p)
{
    return *p;
}

void cj_ptrset(int64_t* p, int64_t v)
{
    *p = v;
}
