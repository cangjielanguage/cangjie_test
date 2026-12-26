// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#include <stdint.h>

struct Big24 {
    int64_t a;
    int64_t b;
    int64_t c;
};

struct Big16 {
    int64_t x;
    int64_t y;
};

struct Mixed16 {
    int64_t x;
    double d;
};

typedef struct Big24 (*SretBig16Fn)(int64_t, int64_t, int64_t, int64_t, struct Big16, int64_t);

struct Big24 c_sret_big16(int64_t a1, int64_t a2, int64_t a3, int64_t a4, struct Big16 b16, int64_t a5)
{
    struct Big24 r = {a1 + a2 + a3 + a4, b16.x + b16.y, a5};
    return r;
}

struct Big24 c_invoke_cj_sret_big16(SretBig16Fn fn)
{
    struct Big16 b16 = {100, 200};
    return fn(1, 2, 3, 4, b16, 555);
}

struct Big24 c_sret_mixed16(int64_t a1, int64_t a2, int64_t a3, int64_t a4, int64_t a5, struct Mixed16 m)
{
    struct Big24 r = {a1 + a2 + a3 + a4 + a5, m.x, (int64_t)m.d};
    return r;
}

int64_t c_nosret_big16(int64_t a1, int64_t a2, int64_t a3, int64_t a4, struct Big16 b16, int64_t a5)
{
    return a1 + a2 + a3 + a4 + b16.x + b16.y + a5;
}

int64_t c_nosret_mixed16(int64_t a1, int64_t a2, int64_t a3, int64_t a4, int64_t a5, struct Mixed16 m)
{
    return a1 + a2 + a3 + a4 + a5 + m.x + (int64_t)m.d;
}
