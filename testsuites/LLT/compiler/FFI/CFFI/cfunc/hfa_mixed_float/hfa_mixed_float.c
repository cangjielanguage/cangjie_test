// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

struct Mixed {
    double a;
    float b;
};

struct BackwardMixed {
    float a;
    double b;
};

struct Homogeneous {
    double x;
    double y;
};

struct Nested {
    struct Homogeneous inner;
    float c;
};

double take_mixed(struct Mixed x)
{
    return x.a + (double)x.b;
}

struct Mixed return_mixed(double a, float b)
{
    struct Mixed res;
    res.a = a;
    res.b = b;
    return res;
}

double take_backward_mixed(struct BackwardMixed x)
{
    return (double)x.a + x.b;
}

double take_hfa(struct Homogeneous x)
{
    return x.x + x.y;
}

struct Nested return_nested(double x, double y, float c)
{
    struct Nested res;
    res.inner.x = x;
    res.inner.y = y;
    res.c = c;
    return res;
}

double take_nested(struct Nested x)
{
    return x.inner.x + x.inner.y + (double)x.c;
}
