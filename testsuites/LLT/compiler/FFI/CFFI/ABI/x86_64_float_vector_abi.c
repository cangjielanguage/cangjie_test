// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#include <stdint.h>

struct S2 {
    float x;
    float y;
};

struct S3 {
    float x;
    float y;
    float z;
};

struct S4 {
    float x;
    float y;
    double z;
};

struct S4Rev {
    double z;
    float x;
    float y;
};

struct S4F {
    float a;
    float b;
    float c;
    float d;
};

struct S2I {
    float x;
    float y;
    int64_t z;
};

struct SI2 {
    int64_t z;
    float x;
    float y;
};

int64_t test_s2_s4(struct S2 a0, struct S2 a1, struct S2 a2, struct S2 a3,
                   struct S2 a4, struct S2 a5, struct S2 a6, struct S2 a7,
                   struct S4 a8)
{
    return (int64_t)(a0.x + a1.x + a2.x + a3.x + a4.x + a5.x + a6.x + a7.x + a8.x + a8.y + a8.z);
}

int64_t test_s3(int64_t i0, int64_t i1, int64_t i2, int64_t i3, int64_t i4,
                struct S3 a0, struct S3 a1)
{
    return i0 + i1 + i2 + i3 + i4 + (int64_t)(a0.x + a0.y + a0.z + a1.x + a1.y + a1.z);
}

int64_t test_s2_9_d(struct S2 a0, struct S2 a1, struct S2 a2, struct S2 a3,
                    struct S2 a4, struct S2 a5, struct S2 a6, struct S2 a7,
                    struct S2 a8, double d)
{
    return (int64_t)(a0.x + a0.y + a1.x + a1.y + a2.x + a2.y + a3.x + a3.y +
                     a4.x + a4.y + a5.x + a5.y + a6.x + a6.y + a7.x + a7.y +
                     a8.x + a8.y + d);
}

int64_t test_s2_10(struct S2 a0, struct S2 a1, struct S2 a2, struct S2 a3,
                   struct S2 a4, struct S2 a5, struct S2 a6, struct S2 a7,
                   struct S2 a8, struct S2 a9)
{
    return (int64_t)(a0.x + a0.y + a1.x + a1.y + a2.x + a2.y + a3.x + a3.y +
                     a4.x + a4.y + a5.x + a5.y + a6.x + a6.y + a7.x + a7.y +
                     a8.x + a8.y + a9.x + a9.y);
}

int64_t test_7f_s4_s2(float f0, float f1, float f2, float f3, float f4, float f5, float f6,
                      struct S4 a0, struct S2 a1)
{
    return (int64_t)(f0 + f1 + f2 + f3 + f4 + f5 + f6 + a0.x + a0.y + a0.z + a1.x + a1.y);
}

int64_t test_s4rev_s4f(int64_t i0, int64_t i1, int64_t i2, int64_t i3, int64_t i4, int64_t i5,
                       struct S4Rev a0, struct S4F a1)
{
    return i0 + i1 + i2 + i3 + i4 + i5 + (int64_t)(a0.z + a0.x + a0.y + a1.a + a1.b + a1.c + a1.d);
}

int64_t test_mixed_s2i_si2(int64_t i0, int64_t i1, int64_t i2, int64_t i3, int64_t i4,
                           struct S2I a0, struct SI2 a1)
{
    return i0 + i1 + i2 + i3 + i4 + (int64_t)(a0.x + a0.y) + a0.z + a1.z + (int64_t)(a1.x + a1.y);
}

struct S2 c_ret_s2(float x, float y)
{
    struct S2 r = {x, y};
    return r;
}

struct S3 c_ret_s3(float x, float y, float z)
{
    struct S3 r = {x, y, z};
    return r;
}

struct S4 c_ret_s4(float x, float y, double z)
{
    struct S4 r = {x, y, z};
    return r;
}

typedef struct S2 (*RetS2Fn)(float, float);
typedef struct S3 (*RetS3Fn)(float, float, float);
typedef struct S4 (*RetS4Fn)(float, float, double);
typedef int64_t (*S2S4Fn)(struct S2, struct S2, struct S2, struct S2,
                          struct S2, struct S2, struct S2, struct S2, struct S4);
typedef int64_t (*S3Fn)(int64_t, int64_t, int64_t, int64_t, int64_t, struct S3, struct S3);
typedef int64_t (*S210Fn)(struct S2, struct S2, struct S2, struct S2, struct S2,
                          struct S2, struct S2, struct S2, struct S2, struct S2);

int64_t invoke_cj_callbacks(RetS2Fn r2, RetS3Fn r3, RetS4Fn r4, S2S4Fn f1, S3Fn f2, S210Fn f3)
{
    struct S2 v2 = r2(3.0f, 4.0f);
    if (v2.x != 3.0f || v2.y != 4.0f) {
        return 1;
    }
    struct S3 v3 = r3(5.0f, 6.0f, 7.0f);
    if (v3.x != 5.0f || v3.y != 6.0f || v3.z != 7.0f) {
        return 2;
    }
    struct S4 v4 = r4(8.0f, 9.0f, 10.0);
    if (v4.x != 8.0f || v4.y != 9.0f || v4.z != 10.0) {
        return 3;
    }

    int64_t s1 = f1((struct S2){1.0f, 0.0f}, (struct S2){1.0f, 0.0f}, (struct S2){1.0f, 0.0f},
                    (struct S2){1.0f, 0.0f}, (struct S2){1.0f, 0.0f}, (struct S2){1.0f, 0.0f},
                    (struct S2){1.0f, 0.0f}, (struct S2){1.0f, 0.0f},
                    (struct S4){10.0f, 20.0f, 30.0});
    if (s1 != 68) {
        return 1000 + s1;
    }

    int64_t s2 = f2(1, 1, 1, 1, 1, (struct S3){10.0f, 10.0f, 10.0f}, (struct S3){20.0f, 20.0f, 20.0f});
    if (s2 != 95) {
        return 2000 + s2;
    }

    int64_t s3 = f3((struct S2){1.0f, 2.0f}, (struct S2){3.0f, 4.0f}, (struct S2){5.0f, 6.0f},
                    (struct S2){7.0f, 8.0f}, (struct S2){9.0f, 10.0f}, (struct S2){11.0f, 12.0f},
                    (struct S2){13.0f, 14.0f}, (struct S2){15.0f, 16.0f}, (struct S2){17.0f, 18.0f},
                    (struct S2){19.0f, 20.0f});
    if (s3 != 210) {
        return 3000 + s3;
    }

    return 0;
}
