// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#include <stdbool.h>
#include <stdint.h>
#include <string.h>

struct SI8 {
    int8_t a;
    int64_t z[0];
    int8_t b;
};

struct SF32 {
    float a;
    double z[0];
    float b;
};

struct SF32I8 {
    float a;
    int64_t z[0];
    int8_t b;
};

struct SI8F32 {
    int8_t a;
    double z[0];
    float b;
};

struct SI16I16 {
    int16_t a;
    int64_t z[0];
    int16_t b;
};

struct SI32I32 {
    int32_t a;
    int64_t z[0];
    int32_t b;
};

struct SBoolBool {
    bool a;
    int64_t z[0];
    bool b;
};

struct SInnerI8 {
    int8_t x;
    int64_t z[0];
};

struct SNest {
    struct SInnerI8 a;
    int8_t b;
};

struct SPad8 {
    int8_t a;
    int64_t z[0];
};

struct S12B {
    int32_t a;
    int32_t b;
    int8_t c;
};

struct SBoolI64 {
    bool a;
    int64_t b;
};

struct SInd24 {
    int64_t x;
    int64_t y;
    int64_t z;
};

struct CtrlI8I64 {
    int8_t a;
    int64_t b;
};

struct CtrlF32F64 {
    float a;
    double b;
};

struct CtrlI8F64 {
    int8_t a;
    int64_t z[0];
    double b;
};

int64_t c_take_si8(struct SI8 s)
{
    return (int64_t)s.a * 1000 + (int64_t)s.b;
}

struct SI8 c_ret_si8(int8_t a, int8_t b)
{
    struct SI8 r;
    memset(&r, 0x7f, sizeof(r));
    r.a = a;
    r.b = b;
    return r;
}

typedef int64_t (*TakeSI8Fn)(struct SI8);
typedef struct SI8 (*RetSI8Fn)(int8_t, int8_t);

int64_t c_call_cb_si8(TakeSI8Fn take, RetSI8Fn ret)
{
    struct SI8 arg;
    memset(&arg, 0x5a, sizeof(arg));
    arg.a = -17;
    arg.b = 33;
    if (take(arg) != -16967) {
        return 1;
    }
    struct SI8 v = ret(19, -41);
    if (v.a != 19 || v.b != -41) {
        return 2;
    }
    return 0;
}

int64_t c_take_sf32(struct SF32 s)
{
    return (int64_t)(s.a * 4.0f) * 1000 + (int64_t)(s.b * 4.0f);
}

struct SF32 c_ret_sf32(float a, float b)
{
    struct SF32 r;
    memset(&r, 0x7f, sizeof(r));
    r.a = a;
    r.b = b;
    return r;
}

typedef int64_t (*TakeSF32Fn)(struct SF32);
typedef struct SF32 (*RetSF32Fn)(float, float);

int64_t c_call_cb_sf32(TakeSF32Fn take, RetSF32Fn ret)
{
    struct SF32 arg;
    memset(&arg, 0x5a, sizeof(arg));
    arg.a = -2.25f;
    arg.b = 3.5f;
    if (take(arg) != -8986) {
        return 1;
    }
    struct SF32 v = ret(5.25f, -6.5f);
    if (v.a != 5.25f || v.b != -6.5f) {
        return 2;
    }
    return 0;
}

int64_t c_take_sf32_i8(struct SF32I8 s)
{
    return (int64_t)(s.a * 4.0f) * 1000 + (int64_t)s.b;
}

struct SF32I8 c_ret_sf32_i8(float a, int8_t b)
{
    struct SF32I8 r;
    memset(&r, 0x7f, sizeof(r));
    r.a = a;
    r.b = b;
    return r;
}

typedef int64_t (*TakeSF32I8Fn)(struct SF32I8);
typedef struct SF32I8 (*RetSF32I8Fn)(float, int8_t);

int64_t c_call_cb_sf32_i8(TakeSF32I8Fn take, RetSF32I8Fn ret)
{
    struct SF32I8 arg;
    memset(&arg, 0x5a, sizeof(arg));
    arg.a = 3.25f;
    arg.b = -27;
    if (take(arg) != 12973) {
        return 1;
    }
    struct SF32I8 v = ret(-4.5f, 51);
    if (v.a != -4.5f || v.b != 51) {
        return 2;
    }
    return 0;
}

int64_t c_take_si8_f32(struct SI8F32 s)
{
    return (int64_t)s.a * 1000 + (int64_t)(s.b * 4.0f);
}

struct SI8F32 c_ret_si8_f32(int8_t a, float b)
{
    struct SI8F32 r;
    memset(&r, 0x7f, sizeof(r));
    r.a = a;
    r.b = b;
    return r;
}

typedef int64_t (*TakeSI8F32Fn)(struct SI8F32);
typedef struct SI8F32 (*RetSI8F32Fn)(int8_t, float);

int64_t c_call_cb_si8_f32(TakeSI8F32Fn take, RetSI8F32Fn ret)
{
    struct SI8F32 arg;
    memset(&arg, 0x5a, sizeof(arg));
    arg.a = -15;
    arg.b = 2.75f;
    if (take(arg) != -14989) {
        return 1;
    }
    struct SI8F32 v = ret(37, -1.5f);
    if (v.a != 37 || v.b != -1.5f) {
        return 2;
    }
    return 0;
}

int64_t c_take_si16_i16(struct SI16I16 s)
{
    return (int64_t)s.a * 100000 + (int64_t)s.b;
}

struct SI16I16 c_ret_si16_i16(int16_t a, int16_t b)
{
    struct SI16I16 r;
    memset(&r, 0x7f, sizeof(r));
    r.a = a;
    r.b = b;
    return r;
}

typedef int64_t (*TakeSI16I16Fn)(struct SI16I16);
typedef struct SI16I16 (*RetSI16I16Fn)(int16_t, int16_t);

int64_t c_call_cb_si16_i16(TakeSI16I16Fn take, RetSI16I16Fn ret)
{
    struct SI16I16 arg;
    memset(&arg, 0x5a, sizeof(arg));
    arg.a = -1234;
    arg.b = 5678;
    if (take(arg) != -123394322) {
        return 1;
    }
    struct SI16I16 v = ret(2345, -6789);
    if (v.a != 2345 || v.b != -6789) {
        return 2;
    }
    return 0;
}

int64_t c_take_si32_i32(struct SI32I32 s)
{
    return (int64_t)s.a * 1000000LL + (int64_t)s.b;
}

struct SI32I32 c_ret_si32_i32(int32_t a, int32_t b)
{
    struct SI32I32 r;
    memset(&r, 0x7f, sizeof(r));
    r.a = a;
    r.b = b;
    return r;
}

typedef int64_t (*TakeSI32I32Fn)(struct SI32I32);
typedef struct SI32I32 (*RetSI32I32Fn)(int32_t, int32_t);

int64_t c_call_cb_si32_i32(TakeSI32I32Fn take, RetSI32I32Fn ret)
{
    struct SI32I32 arg;
    memset(&arg, 0x5a, sizeof(arg));
    arg.a = -123456;
    arg.b = 78910;
    if (take(arg) != -123455921090LL) {
        return 1;
    }
    struct SI32I32 v = ret(234567, -89101);
    if (v.a != 234567 || v.b != -89101) {
        return 2;
    }
    return 0;
}

int64_t c_take_sbool_bool(struct SBoolBool s)
{
    return (s.a ? 10 : 0) + (s.b ? 1 : 0);
}

struct SBoolBool c_ret_sbool_bool(bool a, bool b)
{
    struct SBoolBool r;
    memset(&r, 0x7f, sizeof(r));
    r.a = a;
    r.b = b;
    return r;
}

typedef int64_t (*TakeSBoolBoolFn)(struct SBoolBool);
typedef struct SBoolBool (*RetSBoolBoolFn)(bool, bool);

int64_t c_call_cb_sbool_bool(TakeSBoolBoolFn take, RetSBoolBoolFn ret)
{
    struct SBoolBool arg1;
    memset(&arg1, 0x5a, sizeof(arg1));
    arg1.a = false;
    arg1.b = true;
    if (take(arg1) != 1) {
        return 1;
    }
    struct SBoolBool arg2;
    memset(&arg2, 0x5a, sizeof(arg2));
    arg2.a = true;
    arg2.b = false;
    if (take(arg2) != 10) {
        return 2;
    }
    struct SBoolBool v = ret(true, false);
    if (!v.a || v.b) {
        return 3;
    }
    return 0;
}

int64_t c_take_snest(struct SNest s)
{
    return (int64_t)s.a.x * 1000 + (int64_t)s.b;
}

struct SNest c_ret_snest(int8_t x, int8_t b)
{
    struct SNest r;
    memset(&r, 0x7f, sizeof(r));
    r.a.x = x;
    r.b = b;
    return r;
}

typedef int64_t (*TakeSNestFn)(struct SNest);
typedef struct SNest (*RetSNestFn)(int8_t, int8_t);

int64_t c_call_cb_snest(TakeSNestFn take, RetSNestFn ret)
{
    struct SNest arg;
    memset(&arg, 0x5a, sizeof(arg));
    arg.a.x = -21;
    arg.b = 43;
    if (take(arg) != -20957) {
        return 1;
    }
    struct SNest v = ret(31, -53);
    if (v.a.x != 31 || v.b != -53) {
        return 2;
    }
    return 0;
}

struct SPad8 c_ret_pad8(void)
{
    struct SPad8 r;
    memset(&r, 0x7f, sizeof(r));
    r.a = -19;
    return r;
}

typedef struct S12B (*RetS12BFn)(int32_t, int32_t, int8_t);

int64_t c_call_cb_12b(RetS12BFn ret)
{
    struct S12B v = ret(101, -202, -37);
    if (v.a != 101 || v.b != -202 || v.c != -37) {
        return 1;
    }
    return 0;
}

int64_t c_take_mix_bool_ind(struct SBoolI64 a, struct SInd24 b, bool c)
{
    return (a.a ? 1000000 : 0) + a.b * 10000 + b.x * 1000 + b.y * 100 + b.z * 10 + (c ? 1 : 0);
}

typedef int64_t (*MixBoolIndFn)(struct SBoolI64, struct SInd24, bool);

int64_t c_call_cb_mix_bool_ind(MixBoolIndFn fn)
{
    struct SBoolI64 a1;
    memset(&a1, 0x7f, sizeof(a1));
    a1.a = false;
    a1.b = 23;
    struct SInd24 b1 = {5, 6, 7};
    if (fn(a1, b1, true) != 235671) {
        return 1;
    }
    struct SBoolI64 a2;
    memset(&a2, 0x7f, sizeof(a2));
    a2.a = true;
    a2.b = 14;
    struct SInd24 b2 = {3, 2, 1};
    if (fn(a2, b2, false) != 1143210) {
        return 2;
    }
    return 0;
}

int64_t c_take_ctrl_i8_i64(struct CtrlI8I64 s)
{
    return (int64_t)s.a * 1000 + s.b;
}

struct CtrlI8I64 c_ret_ctrl_i8_i64(int8_t a, int64_t b)
{
    struct CtrlI8I64 r;
    memset(&r, 0x7f, sizeof(r));
    r.a = a;
    r.b = b;
    return r;
}

typedef int64_t (*TakeCtrlI8I64Fn)(struct CtrlI8I64);
typedef struct CtrlI8I64 (*RetCtrlI8I64Fn)(int8_t, int64_t);

int64_t c_call_cb_ctrl_i8_i64(TakeCtrlI8I64Fn take, RetCtrlI8I64Fn ret)
{
    struct CtrlI8I64 arg;
    memset(&arg, 0x5a, sizeof(arg));
    arg.a = -29;
    arg.b = 513;
    if (take(arg) != -28487) {
        return 1;
    }
    struct CtrlI8I64 v = ret(47, -619);
    if (v.a != 47 || v.b != -619) {
        return 2;
    }
    return 0;
}

int64_t c_take_ctrl_f32_f64(struct CtrlF32F64 s)
{
    return (int64_t)(s.a * 4.0f) * 1000 + (int64_t)(s.b * 4.0);
}

struct CtrlF32F64 c_ret_ctrl_f32_f64(float a, double b)
{
    struct CtrlF32F64 r;
    memset(&r, 0x7f, sizeof(r));
    r.a = a;
    r.b = b;
    return r;
}

typedef int64_t (*TakeCtrlF32F64Fn)(struct CtrlF32F64);
typedef struct CtrlF32F64 (*RetCtrlF32F64Fn)(float, double);

int64_t c_call_cb_ctrl_f32_f64(TakeCtrlF32F64Fn take, RetCtrlF32F64Fn ret)
{
    struct CtrlF32F64 arg;
    memset(&arg, 0x5a, sizeof(arg));
    arg.a = -1.75f;
    arg.b = 6.25;
    if (take(arg) != -6975) {
        return 1;
    }
    struct CtrlF32F64 v = ret(2.5f, -7.75);
    if (v.a != 2.5f || v.b != -7.75) {
        return 2;
    }
    return 0;
}

int64_t c_take_ctrl_i8_f64(struct CtrlI8F64 s)
{
    return (int64_t)s.a * 1000 + (int64_t)(s.b * 4.0);
}

struct CtrlI8F64 c_ret_ctrl_i8_f64(int8_t a, double b)
{
    struct CtrlI8F64 r;
    memset(&r, 0x7f, sizeof(r));
    r.a = a;
    r.b = b;
    return r;
}

typedef int64_t (*TakeCtrlI8F64Fn)(struct CtrlI8F64);
typedef struct CtrlI8F64 (*RetCtrlI8F64Fn)(int8_t, double);

int64_t c_call_cb_ctrl_i8_f64(TakeCtrlI8F64Fn take, RetCtrlI8F64Fn ret)
{
    struct CtrlI8F64 arg;
    memset(&arg, 0x5a, sizeof(arg));
    arg.a = -11;
    arg.b = 8.5;
    if (take(arg) != -10966) {
        return 1;
    }
    struct CtrlI8F64 v = ret(23, -9.25);
    if (v.a != 23 || v.b != -9.25) {
        return 2;
    }
    return 0;
}
