/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

#include <stdint.h>

typedef struct {
    int64_t x;
    int32_t y;
} CJPoint;

static int32_t (*g_cb)(int32_t) = 0;

void cj_register(int32_t (*f)(int32_t))
{
    g_cb = f;
}

int32_t cj_callcb(int32_t v)
{
    return g_cb ? g_cb(v) : -1;
}

int64_t cj_readpoint(const uint8_t* p)
{
    return *(const int64_t*)p + (int64_t)*(const int32_t*)(p + 8);
}

void cj_writepoint(uint8_t* p, int64_t x, int32_t y)
{
    *(int64_t*)p = x;
    *(int32_t*)(p + 8) = y;
}

int64_t cj_pointsum(const CJPoint* p)
{
    return p->x + (int64_t)p->y;
}

CJPoint cj_pointmk(int64_t x, int32_t y)
{
    CJPoint p;
    p.x = x;
    p.y = y;
    return p;
}
