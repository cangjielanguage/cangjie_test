// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: check_implicit.py
// EXEC: %compiler %cmp_opt -Woff unused --dump-chir %f -o implicit_o0
// EXEC: %python check_implicit.py "implicit_o0_CHIR/[0-9]*_AST_CHIR.chirtxt" "implicit_o0_CHIR/[0-9]*_UnreachableBlockElimination.chirtxt"
// RUN-EXEC-PIPE-0: %run implicit_o0
// EXEC: %compiler %cmp_opt %enableO2 -Woff unused %f -o implicit_o2
// RUN-EXEC-PIPE-0: %run implicit_o2

enum Choice { A | B | C }
enum Payload { Empty | Value(Int64) }

open class Base {}
class Derived <: Base {}

func runeMatch(value: Rune): Int64 {
    match (value) {
        case r'a' | r'z' => 1
        case r'中' | r'文' => 2
        case _ => 3
    }
}

func boolMatch(value: Bool): Int64 {
    match (value) {
        case true => 1
        case false => 0
    }
}

func boolOrMatch(value: Bool): Int64 {
    match (value) {
        case true | false => 77
    }
}

func enumMatch(value: Choice): Int64 {
    match (value) {
        case Choice.A | Choice.B => 1
        case Choice.C => 2
    }
}

func payloadMatch(value: Payload): Int64 {
    match (value) {
        case Payload.Empty => 0
        case Payload.Value(x) => x
    }
}

func runeToInt(value: Rune): UInt64 { UInt64(UInt32(value)) }
func intToRune(value: UInt32): Rune { Rune(value) }
func numeric(value: Int64): Float64 { Float64(Int32(value)) }
func floating(value: Float64): Int64 { Int64(Float32(value)) }
func identity<T>(value: T): T { value }
var nothingCalls: Int64 = 0
var afterNothing: Int64 = 0
var finallyCalls: Int64 = 0
func fail(): Nothing {
    nothingCalls++
    throw Exception("expected")
}

func convertNothingPlain(): Int32 { Int32(fail()) }

func checkNothingPlain(): Bool {
    try {
        let converted = convertNothingPlain()
        afterNothing++
        return false
    } catch (e: Exception) {
        return true
    }
}

func convertNothing(): Bool {
    try {
        let converted = Int32(fail())
        afterNothing++
        return false
    } catch (e: Exception) {
        return true
    } finally {
        finallyCalls++
    }
}

func convertReturn(): Int64 {
    let converted = UInt32(return 42)
    afterNothing++
    return 0
}

func invalidRune(value: UInt32): Bool {
    try {
        let converted = Rune(value)
        return false
    } catch (e: Exception) {
        return true
    }
}

func overflow(value: Int64): Bool {
    try {
        let converted = Int8(value)
        return false
    } catch (e: Exception) {
        return true
    }
}

main(): Int64 {
    if (runeMatch(r'a') != 1 || runeMatch(r'文') != 2 || runeMatch(r'😀') != 3) { return 1 }
    if (boolMatch(true) != 1 || boolMatch(false) != 0) { return 2 }
    if (enumMatch(Choice.A) != 1 || enumMatch(Choice.C) != 2) { return 3 }
    if (payloadMatch(Payload.Empty) != 0 || payloadMatch(Payload.Value(42)) != 42) { return 4 }
    if (runeToInt(r'😀') != 128512 || runeToInt(r'中') != 20013) { return 5 }
    if (intToRune(0x10FFFF) != r'\u{10FFFF}' || intToRune(0x4E2D) != r'中') { return 6 }
    if (numeric(42) != 42.0 || floating(42.5) != 42) { return 7 }
    if (!invalidRune(0xD800) || !invalidRune(0x110000) || invalidRune(0x10FFFF)) { return 8 }
    if (!overflow(128) || overflow(127)) { return 9 }
    let object: Base = Derived()
    let pair: (Base, Base) = (Derived(), Derived())
    if (!(object is Derived) || !(pair[0] is Derived)) { return 10 }
    if (identity<UInt64>(runeToInt(r'a')) != 97) { return 11 }
    if (!convertNothing()) { return 12 }
    if (boolOrMatch(true) != 77 || boolOrMatch(false) != 77) { return 13 }
    if (!checkNothingPlain()) { return 14 }
    if (convertReturn() != 42) { return 15 }
    if (nothingCalls != 2 || afterNothing != 0 || finallyCalls != 1) { return 16 }
    return 0
}
