// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../../pick_defination.py
// EXEC: %compiler %local %f %dumpCHIRDebug -Woff all -o %output
// RUN-EXEC: %run %run_opt %output
// EXEC: %python pick_defination.py return_box_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default10withRegionH" | compare %f
// ASSERT: scan-1 StartRegion()
// ASSERT: scan-1 EndRegion()
// ASSERT: scan-2 = Box(
// ASSERT: scan-begin EndRegion()
// ASSERT: scan-next @local!& = Box(
// EXEC: %python pick_defination.py return_box_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default12optionalCopyH" | compare %f --assert_flag=ASSERT_OPTION
// ASSERT_OPTION: scan-begin EndRegion()
// ASSERT_OPTION: scan-next @local!& = Box(
// ASSERT_OPTION: scan-next @local! = Tuple(

interface I {
    func value(this @local?): Int64
}

struct S <: I {
    let n: Int64
    exclave init(this @local!, n: Int64) { this.n = n }
    public func value(this @local?): Int64 { n }
}

struct C <: Copyable & I {
    public func value(this @local?): Int64 { 5 }
}

func sink(x: I @local!): Unit {
    if (x.value() != 5) { throw Exception("wrong local box") }
}

func direct(x: S @local!): I @local! { x }

func withRegion(x: S @local!): I @local! {
    sink(C())
    return x
}

func cleanup(x: S @local!): I @local! {
    try {
        return x
    } finally {
        sink(C())
    }
}

func returnInFinally(x: S @local!, fallback: I @local!): I @local! {
    try {
        sink(C())
        return fallback
    } finally {
        return x
    }
}

func maybe(x: C): I @local? {
    sink(C())
    return x
}

func choose(x: S @local!, y: S @local!, first: Bool): I @local? {
    sink(C())
    if (first) { x } else { y }
}

func fromLoop(x: S @local!, fallback: I @local!, take: Bool): I @local! {
    sink(C())
    for (i in 0..3) {
        if (take && i == 1) { return x }
    }
    fallback
}

func optionalCopy(x: C): ?I @local! {
    sink(C())
    return x
}

func copyFromLocal(): I @local! {
    let x: C @local! = C()
    x
}

func copyFromMaybe(x: C @local?): I @local! {
    return x
}

func nestedCopy(x: C @local!): ??I @local! {
    return x
}

func optionalValue(): ?Int64 @local! {
    sink(C())
    42
}

func optionalFinally(x: C @local!): ??I @local! {
    try {
        return x
    } finally {
        sink(C())
    }
}

func optionalLoop(x: C @local!, take: Bool): ??I @local! {
    sink(C())
    for (i in 0..3) {
        if (take && i == 1) { return x }
    }
    exclave { None }
}

func readOptional(x: ?I @local?): Int64 {
    match (x) {
        case Some(v) => v.value()
        case None => -1
    }
}

func readNested(x: ??I @local?): Int64 {
    match (x) {
        case Some(Some(v)) => v.value()
        case _ => -1
    }
}

main(): Int64 {
    let x: S @local! = S(7)
    let y: S @local! = S(9)
    if (direct(x).value() != 7 || withRegion(x).value() != 7 || cleanup(x).value() != 7 ||
        maybe(C()).value() != 5 || choose(x, y, true).value() != 7 || choose(x, y, false).value() != 9) {
        return 1
    }
    let fallback = direct(y)
    let result = fromLoop(x, fallback, true)
    let next = direct(y)
    if (next.value() != 9 || result.value() != 7 || fromLoop(x, fallback, false).value() != 9 ||
        returnInFinally(x, fallback).value() != 7) {
        return 1
    }
    let nestedFinally = optionalFinally(C())
    let nestedLoop = optionalLoop(C(), true)
    let copied = optionalCopy(C())
    let localCopy: C @local! = C()
    let maybeCopy: C @local? = C()
    if (copyFromLocal().value() != 5 || copyFromMaybe(maybeCopy).value() != 5 ||
        readNested(nestedCopy(localCopy)) != 5) {
        return 1
    }
    if (readNested(nestedFinally) != 5 || readNested(nestedLoop) != 5 ||
        readNested(optionalLoop(C(), false)) != -1 || readOptional(copied) != 5 || (optionalValue() ?? 0) != 42) {
        return 1
    }
    0
}
