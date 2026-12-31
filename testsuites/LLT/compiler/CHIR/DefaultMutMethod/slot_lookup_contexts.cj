// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for #1819: locate mut wrappers by interface instance and vtable slot.
// EXEC: %compiler %cmp_opt -O0 -Woff unused %f -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt %enableO2 -Woff unused %f -o %output
// EXEC-PIPE-0: %run %output

interface I<T> {
    mut func echo<U>(value: T, tag: U): T { value }
    mut func keepTag<U>(value: T, tag: U): U { tag }
    mut operator func +(value: T): T { value }
}

struct Both <: I<String> & I<Int32> {}
struct Nested<T> <: I<Array<T>> & I<Int32> {}
struct Extended<T> {}
extend<T> Extended<T> <: I<T> {}

func echoNested<T>(value: T): T {
    var nested = Nested<T>()
    let result = nested.echo<Bool>([value], true)
    if (nested.echo<String>(Int32(-1234567), "integer instance") != Int32(-1234567)) {
        throw Exception("wrong interface instance")
    }
    return result[0]
}

func echoExtended<T>(value: T): T {
    var extended = Extended<T>()
    return extended.echo<Bool>(value, true)
}

@OverflowWrapping
func wrapping(): Bool {
    var both = Both()
    return (both + Int32(-1234567)) == Int32(-1234567) && (both + "wrapping") == "wrapping"
}

@OverflowSaturating
func saturating(): Bool {
    var both = Both()
    return (both + Int32(-1234567)) == Int32(-1234567) && (both + "saturating") == "saturating"
}

main(): Int64 {
    var both = Both()
    let text = "method type arguments do not identify the mut wrapper"
    let number = Int32(-1234567)
    if (both.echo<Bool>(text, true) != text) { return 1 }
    if (both.echo<String>(text, "another U") != text) { return 2 }
    if (both.keepTag<String>(number, text) != text) { return 3 }
    if (both.keepTag<Int32>(text, number) != number) { return 4 }
    if (echoNested<String>(text) != text) { return 5 }
    if (echoNested<Int32>(number) != number) { return 6 }
    if (echoExtended<String>(text) != text) { return 7 }
    if (echoExtended<Int32>(number) != number) { return 8 }
    if ((both + number) != number || (both + text) != text) { return 9 }
    if (!wrapping() || !saturating()) { return 10 }
    return 0
}
