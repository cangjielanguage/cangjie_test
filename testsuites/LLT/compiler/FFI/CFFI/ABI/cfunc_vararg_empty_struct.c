// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#include <stdarg.h>
#include <stdbool.h>
#include <stdint.h>

struct Empty {};

struct OnlyZeroVA {
    int64_t z[0];
};

int64_t c_vararg_empty_f32(struct Empty e, int32_t tag, ...)
{
    (void)e;
    va_list ap;
    va_start(ap, tag);
    double v = va_arg(ap, double);
    va_end(ap);
    return (int64_t)tag + (int64_t)(v * 100.0);
}

int64_t c_vararg_empty_i8(struct Empty e, int32_t tag, ...)
{
    (void)e;
    va_list ap;
    va_start(ap, tag);
    int v = va_arg(ap, int);
    va_end(ap);
    return (int64_t)tag + (int64_t)(int8_t)v;
}

int64_t c_vararg_two_empty_ints(struct Empty e, struct OnlyZeroVA z, int8_t i_fixed, float f_fixed, int32_t tag, ...)
{
    (void)e;
    (void)z;
    va_list ap;
    va_start(ap, tag);
    int v_i8 = va_arg(ap, int);
    int v_u8 = va_arg(ap, int);
    int v_i16 = va_arg(ap, int);
    int v_u16 = va_arg(ap, int);
    int v_bool = va_arg(ap, int);
    double v_f32 = va_arg(ap, double);
    va_end(ap);

    int64_t ok = (i_fixed == -3 && f_fixed == 1.5f && tag == 7 && (int8_t)v_i8 == -5 && (uint8_t)v_u8 == 200 &&
                     (int16_t)v_i16 == -300 && (uint16_t)v_u16 == 60000 && v_bool == 1 && v_f32 == 2.5) ?
        1 :
        0;
    if (!ok) {
        return -1;
    }
    return (int64_t)i_fixed + (int64_t)(f_fixed * 10.0f) + (int64_t)tag + (int64_t)(int8_t)v_i8 +
        (int64_t)(uint8_t)v_u8 + (int64_t)(int16_t)v_i16 + (int64_t)(uint16_t)v_u16 + (int64_t)v_bool +
        (int64_t)(v_f32 * 10.0);
}
