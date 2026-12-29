// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#include <stdbool.h>
#include <stdint.h>

struct Big {
    int64_t a;
    int64_t b;
};

struct SI64I8 {
    int64_t a;
    int8_t b;
};

static int64_t take_big_i8(struct Big big, int8_t c)
{
    return big.a + big.b + (int64_t)c;
}

static int64_t take_big_subwords(struct Big big, uint8_t u8, int16_t i16, uint16_t u16, bool fl)
{
    return big.a + big.b + (int64_t)u8 + (int64_t)i16 + (int64_t)u16 + (fl ? 1 : 0);
}

static int64_t take_si64i8_bool_i8(struct SI64I8 s, bool fl, int8_t c)
{
    return s.a + (int64_t)s.b + (fl ? 1 : 0) + (int64_t)c;
}

int64_t (*get_big_i8_fn(void))(struct Big, int8_t)
{
    return take_big_i8;
}

int64_t (*get_big_subwords_fn(void))(struct Big, uint8_t, int16_t, uint16_t, bool)
{
    return take_big_subwords;
}

int64_t (*get_si64i8_bool_i8_fn(void))(struct SI64I8, bool, int8_t)
{
    return take_si64i8_bool_i8;
}
