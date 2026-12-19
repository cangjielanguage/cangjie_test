// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: numeric_cast_plugin.cj
// EXEC: %set_stdx_path %compiler %cmp_opt %cangjie-stdx-import-path -L $CANGJIE_STDX_PATH -lstdx.chir -lstdx.plugin.manager numeric_cast_plugin.cj --output-type=dylib -o libnumeric_cast_plugin.%dylib_suffix
// EXEC: %set_stdx_path %compiler %cmp_opt -Woff unused %f --plugin=./libnumeric_cast_plugin.%dylib_suffix -o consteval_o0
// RUN-EXEC-PIPE-0: %run consteval_o0
// EXEC: %set_stdx_path %compiler %cmp_opt %enableO2 -Woff unused %f --plugin=./libnumeric_cast_plugin.%dylib_suffix -o consteval_o2
// RUN-EXEC-PIPE-0: %run consteval_o2

const func cast_int_bool(value: Int64): Bool { false }
const func cast_float_bool(value: Float64): Bool { false }
const func cast_nan_bool(value: Float64): Bool { false }
const func cast_posinf_bool(value: Float64): Bool { false }
const func cast_neginf_bool(value: Float64): Bool { false }
const func cast_posinf_float(value: Float64): Float64 { 0.0 }
const func cast_bool_rune(value: Bool): Rune { r'\0' }
const func cast_bool_float(value: Bool): Float64 { 0.0 }
const func cast_rune_float(value: Rune): Float64 { 0.0 }
const func cast_rune_half(value: Rune): Float16 { 0.0 }
const func cast_float_half(value: Float64): Float16 { 0.0 }
const func cast_rune_int(value: Rune): Int64 { 0 }
const func cast_rune_rune(value: Rune): Rune { r'\0' }
const func cast_bool_bool(value: Bool): Bool { false }
const func wrap_rune_int(value: Rune): Int8 { 0 }
const func sat_rune_int(value: Rune): Int8 { 0 }
const func cast_float_int(value: Float64): Int8 { 0 }
const func sat_float_int(value: Float64): Int8 { 0 }
const func wrap_float_int(value: Float64): Int8 { 0 }
const func sat_nan_int(value: Float64): Int8 { 0 }
const func sat_posinf_int(value: Float64): Int8 { 0 }
const func wrap_neginf_int(value: Float64): Int8 { 0 }
const func try_float_rune(value: Float64, seed: Int64): Rune {
    try {
        seed + 1
        return r'\0'
    } catch (_: Exception) {
        return r'\u{FFFD}'
    }
}
const func try_int_rune(value: Int64, seed: Int64): Rune {
    try {
        seed + 1
        return r'\0'
    } catch (_: Exception) {
        return r'\u{FFFD}'
    }
}
const FROM_INT = cast_int_bool(-2)
// Compute negative zero after plugin serialization, which can merge signed-zero literals.
const FROM_ZERO = cast_float_bool(-1.0 / cast_posinf_float(0.0))
const FROM_POSZERO = cast_float_bool(0.0)
const FROM_NAN = cast_nan_bool(0.0)
const FROM_POSINF = cast_posinf_bool(0.0)
const FROM_NEGINF = cast_neginf_bool(0.0)
const FROM_BOOL = cast_bool_rune(true)
const BOOL_FLOAT = cast_bool_float(true)
const RUNE_FLOAT = cast_rune_float(r'😀')
const RUNE_HALF = cast_rune_half(r'中')
const HALF_TIE_DOWN = cast_float_half(1.00048828125)
const HALF_TIE_UP = cast_float_half(1.00146484375)
const HALF_SUBNORMAL = cast_float_half(0.0000000894069671630859375)
const RUNE_INT = cast_rune_int(r'中')
const RUNE_SAME = cast_rune_rune(r'😀')
const BOOL_SAME = cast_bool_bool(true)
const RUNE_WRAP = wrap_rune_int(r'\u{80}')
const RUNE_SAT = sat_rune_int(r'\u{80}')
const FLOAT_TRUNC = cast_float_int(-128.9)
const NAN_SAT = sat_nan_int(0.0)
const INF_SAT = sat_posinf_int(0.0)
// Wrapping intentionally uses the same saturating behavior for float-to-integer casts.
const NINF_WRAP = wrap_neginf_int(0.0)
const FLOAT_RUNE = try_float_rune(65.9, 1)
const FLOAT_ZERO_RUNE = try_float_rune(-0.5, 1)
const INT_RUNE = try_int_rune(1114111, 1)
const INVALID_FLOAT_RUNE = try_float_rune(55296.0, 1)
const INVALID_INT_RUNE = try_int_rune(1114112, 1)

main() {
    if (!FROM_INT || FROM_ZERO || FROM_POSZERO || !FROM_NAN || !FROM_POSINF || !FROM_NEGINF ||
        FROM_BOOL != r'\u{1}') { return 1 }
    if (BOOL_FLOAT != 1.0 || RUNE_FLOAT != 128512.0 || RUNE_INT != 20013 || RUNE_HALF != 20016.0) { return 2 }
    if (RUNE_SAME != r'😀' || !BOOL_SAME) { return 3 }
    if (RUNE_WRAP != -128 || RUNE_SAT != 127 || FLOAT_TRUNC != -128) { return 4 }
    if (NAN_SAT != 0 || INF_SAT != 127 || NINF_WRAP != -128) { return 5 }
    if (FLOAT_RUNE != r'A' || FLOAT_ZERO_RUNE != r'\0' || INT_RUNE != r'\u{10FFFF}') { return 6 }
    if (HALF_TIE_DOWN != 1.0 || HALF_TIE_UP != 1.001953125 ||
        HALF_SUBNORMAL != 0.00000011920928955078125) { return 7 }
    if (INVALID_FLOAT_RUNE != r'\u{FFFD}' || INVALID_INT_RUNE != r'\u{FFFD}') { return 8 }
    return 0
}
