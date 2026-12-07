// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: numeric_cast_plugin.cj
// EXEC: %set_stdx_path %compiler %cmp_opt %cangjie-stdx-import-path -L $CANGJIE_STDX_PATH -lstdx.chir -lstdx.plugin.manager numeric_cast_plugin.cj --output-type=dylib -o libnumeric_cast_plugin.%dylib_suffix
// EXEC: %set_stdx_path %compiler %cmp_opt -Woff unused %f --plugin=./libnumeric_cast_plugin.%dylib_suffix -o boundaries_o0
// RUN-EXEC-PIPE-0: %run boundaries_o0
// EXEC: %set_stdx_path %compiler %cmp_opt %enableO2 -Woff unused %f --plugin=./libnumeric_cast_plugin.%dylib_suffix -o boundaries_o2
// RUN-EXEC-PIPE-0: %run boundaries_o2

func cast_float_bool(value: Float64): Bool { false }
func cast_int_bool(value: Int64): Bool { false }
func cast_rune_float(value: Rune): Float64 { 0.0 }
func cast_bool_float(value: Bool): Float64 { 0.0 }
func cast_float_rune(value: Float64): Rune { r'\0' }
func cast_int_rune(value: Int64): Rune { r'\0' }
func cast_rune_int(value: Rune): Int8 { 0 }
func wrap_rune_int(value: Rune): Int8 { 0 }
func sat_rune_int(value: Rune): Int8 { 0 }
func sat_float_int(value: Float64): Int8 { 0 }
func wrap_float_int(value: Float64): Int8 { 0 }

func try_float_rune(value: Float64, seed: Int64): Rune {
    try {
        let checked = Int8(seed)
        return r'\0'
    } catch (e: Exception) {
        throw e
    }
}

func mustThrow(action: () -> Unit): Unit {
    var caught = false
    try {
        action()
    } catch (_: Exception) {
        caught = true
    }
    if (!caught) { throw Exception("expected conversion to throw") }
}

main() {
    if (cast_float_bool(0.0) || cast_float_bool(-1.0 / Float64.Inf) || !cast_float_bool(-0.5) ||
        !cast_float_bool(Float64.NaN) || !cast_float_bool(Float64.Inf) ||
        !cast_float_bool(-Float64.Inf)) { return 1 }
    if (cast_int_bool(0) || !cast_int_bool(2) || !cast_int_bool(-2)) { return 2 }
    if (cast_rune_float(r'😀') != 128512.0 || cast_bool_float(true) != 1.0 ||
        cast_bool_float(false) != 0.0) { return 3 }
    if (cast_float_rune(65.9) != r'A' || cast_float_rune(-0.5) != r'\0' ||
        cast_float_rune(1114111.9) != r'\u{10FFFF}') { return 4 }
    if (try_float_rune(65.9, 1) != r'A') { return 5 }
    mustThrow({ => cast_float_rune(Float64.NaN); () })
    mustThrow({ => cast_float_rune(Float64.Inf); () })
    mustThrow({ => cast_float_rune(-1.0); () })
    mustThrow({ => cast_float_rune(55296.9); () })
    mustThrow({ => cast_float_rune(57343.0); () })
    mustThrow({ => cast_float_rune(1114112.0); () })
    mustThrow({ => try_float_rune(55296.0, 1); () })
    mustThrow({ => cast_int_rune(55296); () })
    mustThrow({ => cast_int_rune(1114112); () })
    mustThrow({ => cast_rune_int(r'\u{80}'); () })
    if (wrap_rune_int(r'\u{80}') != -128 || sat_rune_int(r'\u{80}') != 127) { return 6 }
    // Float-to-integer casts saturate for every non-throwing strategy, including Wrapping.
    if (sat_float_int(Float64.NaN) != 0 || sat_float_int(Float64.Inf) != 127 ||
        sat_float_int(-Float64.Inf) != -128 || wrap_float_int(Float64.NaN) != 0 ||
        wrap_float_int(Float64.Inf) != 127 || wrap_float_int(-Float64.Inf) != -128) { return 7 }
    return 0
}
