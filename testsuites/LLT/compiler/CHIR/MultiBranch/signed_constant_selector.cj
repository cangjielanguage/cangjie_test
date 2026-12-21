// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: signed_multibranch_plugin.cj check_signed_selector.py
// EXEC: %set_stdx_path %compiler %cmp_opt %cangjie-stdx-import-path -L $CANGJIE_STDX_PATH -lstdx.chir -lstdx.plugin.manager signed_multibranch_plugin.cj --output-type=dylib -o libsigned_multibranch_plugin.%dylib_suffix
// EXEC: %compiler %cmp_opt -O0 %f -o unsigned_control
// RUN-EXEC: %run unsigned_control
// EXEC: %compiler %cmp_opt -O2 %f -o unsigned_control_o2
// RUN-EXEC: %run unsigned_control_o2
// EXEC: %set_stdx_path %compiler %cmp_opt -O0 %f --plugin=./libsigned_multibranch_plugin.%dylib_suffix -o signed_o0
// RUN-EXEC: %run signed_o0
// EXEC: %set_stdx_path %compiler %cmp_opt -O2 %f --plugin=./libsigned_multibranch_plugin.%dylib_suffix %disableConstPropagation -o signed_nocp
// RUN-EXEC: %run signed_nocp
// EXEC: %set_stdx_path %compiler %cmp_opt -O2 %diag_json --dump-chir %f --plugin=./libsigned_multibranch_plugin.%dylib_suffix -o signed_o2 > signed_o2.log 2>&1
// EXEC: %python check_signed_selector.py "signed_o2_CHIR/*_PLUGIN.chirtxt" signed_o2.log %f
// RUN-EXEC: %run signed_o2

// Issue #2109: the plugin uses signed selectors with zero-extended case patterns.
// The unsigned control and all signed optimization modes must select the same cases.

func signed_8_negative_one(): Int64 {
    let zero: UInt8 = 0
    let selector: UInt8 = zero + 255
    match (selector) {
        case 255 => 11 // REACHABLE
        case 128 => 22
        case 1 => 33
        case _ => 44
    }
}

func signed_8_minimum(): Int64 {
    let zero: UInt8 = 0
    let selector: UInt8 = zero + 128
    match (selector) {
        case 255 => 11
        case 128 => 22 // REACHABLE
        case 1 => 33
        case _ => 44
    }
}

func signed_8_positive(): Int64 {
    let zero: UInt8 = 0
    let selector: UInt8 = zero + 1
    match (selector) {
        case 255 => 11
        case 128 => 22
        case 1 => 33 // REACHABLE
        case _ => 44
    }
}

func signed_8_default(): Int64 {
    let zero: UInt8 = 0
    let selector: UInt8 = zero + 0
    match (selector) {
        case 255 => 11
        case 128 => 22
        case 1 => 33
        case _ => 44 // REACHABLE
    }
}

func signed_16_negative_one(): Int64 {
    let zero: UInt16 = 0
    let selector: UInt16 = zero + 65535
    match (selector) {
        case 65535 => 11 // REACHABLE
        case 32768 => 22
        case 1 => 33
        case _ => 44
    }
}

func signed_16_minimum(): Int64 {
    let zero: UInt16 = 0
    let selector: UInt16 = zero + 32768
    match (selector) {
        case 65535 => 11
        case 32768 => 22 // REACHABLE
        case 1 => 33
        case _ => 44
    }
}

func signed_16_positive(): Int64 {
    let zero: UInt16 = 0
    let selector: UInt16 = zero + 1
    match (selector) {
        case 65535 => 11
        case 32768 => 22
        case 1 => 33 // REACHABLE
        case _ => 44
    }
}

func signed_16_default(): Int64 {
    let zero: UInt16 = 0
    let selector: UInt16 = zero + 0
    match (selector) {
        case 65535 => 11
        case 32768 => 22
        case 1 => 33
        case _ => 44 // REACHABLE
    }
}

func signed_32_negative_one(): Int64 {
    let zero: UInt32 = 0
    let selector: UInt32 = zero + 4294967295
    match (selector) {
        case 4294967295 => 11 // REACHABLE
        case 2147483648 => 22
        case 1 => 33
        case _ => 44
    }
}

func signed_32_minimum(): Int64 {
    let zero: UInt32 = 0
    let selector: UInt32 = zero + 2147483648
    match (selector) {
        case 4294967295 => 11
        case 2147483648 => 22 // REACHABLE
        case 1 => 33
        case _ => 44
    }
}

func signed_32_positive(): Int64 {
    let zero: UInt32 = 0
    let selector: UInt32 = zero + 1
    match (selector) {
        case 4294967295 => 11
        case 2147483648 => 22
        case 1 => 33 // REACHABLE
        case _ => 44
    }
}

func signed_32_default(): Int64 {
    let zero: UInt32 = 0
    let selector: UInt32 = zero + 0
    match (selector) {
        case 4294967295 => 11
        case 2147483648 => 22
        case 1 => 33
        case _ => 44 // REACHABLE
    }
}

func signed_64_negative_one(): Int64 {
    let zero: UInt64 = 0
    let selector: UInt64 = zero + 18446744073709551615
    match (selector) {
        case 18446744073709551615 => 11 // REACHABLE
        case 9223372036854775808 => 22
        case 1 => 33
        case _ => 44
    }
}

func signed_64_minimum(): Int64 {
    let zero: UInt64 = 0
    let selector: UInt64 = zero + 9223372036854775808
    match (selector) {
        case 18446744073709551615 => 11
        case 9223372036854775808 => 22 // REACHABLE
        case 1 => 33
        case _ => 44
    }
}

func signed_64_positive(): Int64 {
    let zero: UInt64 = 0
    let selector: UInt64 = zero + 1
    match (selector) {
        case 18446744073709551615 => 11
        case 9223372036854775808 => 22
        case 1 => 33 // REACHABLE
        case _ => 44
    }
}

func signed_64_default(): Int64 {
    let zero: UInt64 = 0
    let selector: UInt64 = zero + 0
    match (selector) {
        case 18446744073709551615 => 11
        case 9223372036854775808 => 22
        case 1 => 33
        case _ => 44 // REACHABLE
    }
}

main(): Int64 {
    if (signed_8_negative_one() != 11) { return 1 }
    if (signed_8_minimum() != 22) { return 2 }
    if (signed_8_positive() != 33) { return 3 }
    if (signed_8_default() != 44) { return 4 }
    if (signed_16_negative_one() != 11) { return 5 }
    if (signed_16_minimum() != 22) { return 6 }
    if (signed_16_positive() != 33) { return 7 }
    if (signed_16_default() != 44) { return 8 }
    if (signed_32_negative_one() != 11) { return 9 }
    if (signed_32_minimum() != 22) { return 10 }
    if (signed_32_positive() != 33) { return 11 }
    if (signed_32_default() != 44) { return 12 }
    if (signed_64_negative_one() != 11) { return 13 }
    if (signed_64_minimum() != 22) { return 14 }
    if (signed_64_positive() != 33) { return 15 }
    if (signed_64_default() != 44) { return 16 }
    return 0
}
