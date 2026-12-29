// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#include <stdint.h>

struct Vec3d {
    double v[3];
};

struct Pair {
    float v[2];
};

struct Vec4f {
    struct Pair first;
    struct Pair second;
};

struct Vec5d {
    double v[5];
};

struct Int3 {
    int64_t v[3];
};

struct ZeroArr {
    double a[1];
    double z[0];
    double b;
};

struct ZeroMid {
    double a;
    double z[0];
    double b;
};

double sum_vec3d(struct Vec3d x)
{
    return x.v[0] + x.v[1] + x.v[2];
}

struct Vec3d make_vec3d(double a, double b, double c)
{
    struct Vec3d res;
    res.v[0] = a;
    res.v[1] = b;
    res.v[2] = c;
    return res;
}

struct Vec4f round_trip_vec4f(struct Vec4f x)
{
    struct Vec4f res;
    res.first.v[0] = x.first.v[0] + 1.0f;
    res.first.v[1] = x.first.v[1] + 2.0f;
    res.second.v[0] = x.second.v[0] + 3.0f;
    res.second.v[1] = x.second.v[1] + 4.0f;
    return res;
}

double sum_vec5d(struct Vec5d x)
{
    return x.v[0] + x.v[1] + x.v[2] + x.v[3] + x.v[4];
}

int64_t sum_int3(struct Int3 x)
{
    return x.v[0] + x.v[1] + x.v[2];
}

double sum_zero_arr(struct ZeroArr s, uint64_t x, uint64_t y)
{
    (void)x;
    (void)y;
    return s.a[0] + s.b;
}

double sum_zero_mid(struct ZeroMid s, uint64_t x, uint64_t y)
{
    (void)x;
    (void)y;
    return s.a + s.b;
}
