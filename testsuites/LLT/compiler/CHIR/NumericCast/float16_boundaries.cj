// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: numeric_cast_plugin.cj
// EXEC: %set_stdx_path %compiler %cmp_opt %cangjie-stdx-import-path -L $CANGJIE_STDX_PATH -lstdx.chir -lstdx.plugin.manager numeric_cast_plugin.cj --output-type=dylib -o libnumeric_cast_plugin.%dylib_suffix
// EXEC: %set_stdx_path %compiler %cmp_opt -Woff unused %f --plugin=./libnumeric_cast_plugin.%dylib_suffix -o float16_o0
// RUN-EXEC-PIPE-0: %run float16_o0
// EXEC: %set_stdx_path %compiler %cmp_opt %enableO2 -Woff unused %f --plugin=./libnumeric_cast_plugin.%dylib_suffix -o float16_o2
// RUN-EXEC-PIPE-0: %run float16_o2

const func cast_to_half(value: Float64): Float16 { 0.0 }
const func cast_from_half(value: Float16): Float64 { 0.0 }
const func cast_nan_half(value: Float64): Float16 { 0.0 }
const func cast_posinf_half(value: Float64): Float16 { 0.0 }
const func cast_neginf_half(value: Float64): Float16 { 0.0 }

const func roundHalf(value: Float64): Float64 {
    // Widen during interpretation so emitting a Float16 literal cannot hide incorrect rounding.
    cast_from_half(cast_to_half(value))
}

func cast_to_half_runtime(value: Float64): Float16 { 0.0 }
func cast_from_half_runtime(value: Float16): Float64 { 0.0 }
func runtimeHalf(value: Float64): Float64 {
    cast_from_half_runtime(cast_to_half_runtime(value))
}

const MAX_FINITE = roundHalf(65504.0)
const BELOW_OVERFLOW = roundHalf(65519.0)
const OVERFLOW_TIE = roundHalf(65520.0)
const ABOVE_OVERFLOW = roundHalf(65521.0)
const NEG_MAX_FINITE = roundHalf(-65504.0)
const NEG_BELOW_OVERFLOW = roundHalf(-65519.0)
const NEG_OVERFLOW_TIE = roundHalf(-65520.0)
const NEG_ABOVE_OVERFLOW = roundHalf(-65521.0)
const MIN_NORMAL = roundHalf(0.00006103515625)
const MAX_SUBNORMAL = roundHalf(0.000060975551605224609375)
const NORMAL_BOUNDARY_TIE = roundHalf(0.0000610053539276123046875)
const BELOW_NORMAL_TIE = roundHalf(0.00006099045276641845703125)
const ABOVE_NORMAL_TIE = roundHalf(0.00006102025508880615234375)
const MIN_SUBNORMAL = roundHalf(0.000000059604644775390625)
const ZERO_TIE = roundHalf(0.0000000298023223876953125)
const NEG_ZERO_TIE = roundHalf(-0.0000000298023223876953125)
const BELOW_ZERO_TIE = roundHalf(0.00000001490116119384765625)
const ABOVE_ZERO_TIE = roundHalf(0.00000004470348358154296875)
const SUBNORMAL_TIE = roundHalf(0.0000000894069671630859375)
const EVEN_TIE_DOWN = roundHalf(1.00048828125)
const EVEN_TIE_UP = roundHalf(1.00146484375)
const POS_ZERO = roundHalf(0.0)
// Feed an interpreted negative zero back into the cast to check signed-zero preservation.
const NEG_ZERO = roundHalf(NEG_ZERO_TIE)
const NAN = cast_from_half(cast_nan_half(0.0))
const POS_INF = cast_from_half(cast_posinf_half(0.0))
const NEG_INF = cast_from_half(cast_neginf_half(0.0))

func check(value: Float64, input: Float64, expected: Float64): Unit {
    let native = runtimeHalf(input)
    if (value != expected || native != expected) {
        throw Exception("Float16 rounding mismatch for ${input}: const=${value}, native=${native}, expected=${expected}")
    }
}

func checkZero(value: Float64, input: Float64, reciprocal: Float64): Unit {
    check(value, input, 0.0)
    if (1.0 / value != reciprocal || 1.0 / runtimeHalf(input) != reciprocal) {
        throw Exception("Float16 zero sign mismatch for ${input}")
    }
}

main() {
    check(MAX_FINITE, 65504.0, 65504.0)
    check(BELOW_OVERFLOW, 65519.0, 65504.0)
    check(OVERFLOW_TIE, 65520.0, Float64.Inf)
    check(ABOVE_OVERFLOW, 65521.0, Float64.Inf)
    check(NEG_MAX_FINITE, -65504.0, -65504.0)
    check(NEG_BELOW_OVERFLOW, -65519.0, -65504.0)
    check(NEG_OVERFLOW_TIE, -65520.0, -Float64.Inf)
    check(NEG_ABOVE_OVERFLOW, -65521.0, -Float64.Inf)
    check(MIN_NORMAL, 0.00006103515625, 0.00006103515625)
    check(MAX_SUBNORMAL, 0.000060975551605224609375, 0.000060975551605224609375)
    check(NORMAL_BOUNDARY_TIE, 0.0000610053539276123046875, 0.00006103515625)
    check(BELOW_NORMAL_TIE, 0.00006099045276641845703125, 0.000060975551605224609375)
    check(ABOVE_NORMAL_TIE, 0.00006102025508880615234375, 0.00006103515625)
    check(MIN_SUBNORMAL, 0.000000059604644775390625, 0.000000059604644775390625)
    checkZero(ZERO_TIE, 0.0000000298023223876953125, Float64.Inf)
    checkZero(NEG_ZERO_TIE, -0.0000000298023223876953125, -Float64.Inf)
    checkZero(BELOW_ZERO_TIE, 0.00000001490116119384765625, Float64.Inf)
    check(ABOVE_ZERO_TIE, 0.00000004470348358154296875, 0.000000059604644775390625)
    check(SUBNORMAL_TIE, 0.0000000894069671630859375, 0.00000011920928955078125)
    check(EVEN_TIE_DOWN, 1.00048828125, 1.0)
    check(EVEN_TIE_UP, 1.00146484375, 1.001953125)
    checkZero(POS_ZERO, 0.0, Float64.Inf)
    checkZero(NEG_ZERO, -1.0 / Float64.Inf, -Float64.Inf)
    check(POS_INF, Float64.Inf, Float64.Inf)
    check(NEG_INF, -Float64.Inf, -Float64.Inf)
    let nativeNaN = runtimeHalf(Float64.NaN)
    if (NAN == NAN || nativeNaN == nativeNaN) { return 1 }
    return 0
}
