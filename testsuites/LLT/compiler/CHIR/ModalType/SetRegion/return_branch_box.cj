// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A copy value returned through the branches of an 'if' / 'match' / 'try' expression, including branches that
// forward it via temporaries and 'finally' blocks, must only be boxed after the caller region has been closed.
// Otherwise the returned interface refers to memory that is reclaimed by EndRegion. The branches of the "mixed"
// functions return copy values of different types.

// LEVEL: 0
// DEPENDENCE: ../../pick_defination.py
// EXEC: %compiler %local %f %dumpCHIRDebug -Woff all -o %output
// RUN-EXEC: %run %run_opt %output
// EXEC: %python pick_defination.py return_branch_box_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default8nestedIfH" | compare %f --assert_flag=ASSERT_IF
// ASSERT_IF: scan-1 StartRegion()
// ASSERT_IF: scan-begin EndRegion()
// ASSERT_IF: scan-after = Box(
// EXEC: %python pick_defination.py return_branch_box_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default11nestedMatchH" | compare %f --assert_flag=ASSERT_MATCH
// ASSERT_MATCH: scan-1 StartRegion()
// ASSERT_MATCH: scan-begin EndRegion()
// ASSERT_MATCH: scan-after = Box(
// EXEC: %python pick_defination.py return_branch_box_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default10tryFinallyH" | compare %f --assert_flag=ASSERT_TRY
// ASSERT_TRY: scan-1 StartRegion()
// ASSERT_TRY: scan-begin EndRegion()
// ASSERT_TRY: scan-after = Box(
// EXEC: %compiler %local %cmp_opt %enableO2 %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output

interface I {
    func value(this @local?): Int64
}

struct A <: Copyable & I {
    let n: Int64
    init(n: Int64) { this.n = n }
    public func value(this @local?): Int64 { n }
}

struct B <: Copyable & I {
    let n: Int64
    init(n: Int64) { this.n = n }
    public func value(this @local?): Int64 { n * 10 }
}

struct D <: Copyable & ToString {
    let n: Int64
    init(n: Int64) { this.n = n }
    public func toString(): String { "D${n}" }
    public exclave func toString(this @local?): String @local! { "D${n}" }
}

var trace: Int64 = 0

func sink(x: I @local!): Unit {
    if (x.value() != 5) { throw Exception("sink") }
}

// A new caller region that is closed on return, so it is likely to reuse the memory of an earlier closed region.
func clobber(n: Int64): I @local! {
    B(n)
}

func nestedIf(x: A @local!, y: A @local!, first: Bool): I @local? {
    sink(A(5))
    if (first) {
        if (x.value() == 7) { x } else { y }
    } else { y }
}

func forwardedIf(x: A @local!, y: A @local!, k: Int64): I @local! {
    sink(A(5))
    if (k == 0) {
        let t = x
        let u = t
        u
    } else if (k == 1) {
        let t = y
        t
    } else {
        y
    }
}

// 'if' branches of different copy types.
func mixedIf(first: Bool): ToString @local? {
    sink(A(5))
    if (first) { D(1) } else { 2 }
}

func mixedNestedIf(first: Bool): ToString @local? {
    sink(A(5))
    if (first) { D(1) } else { if (first) { 2 } else { 3 } }
}

func mixedBlockIf(first: Bool): ToString @local? {
    sink(A(5))
    if (first) {
        let d = D(1)
        d
    } else {
        let n = 2
        n
    }
}

func nestedMatch(x: A @local!, y: A @local!, k: Int64): I @local! {
    sink(A(5))
    match (k) {
        case 0 =>
            match (x.value()) {
                case 7 => x
                case _ => y
            }
        case _ => y
    }
}

func forwardedMatch(x: A @local!, y: A @local!, k: Int64): I @local! {
    sink(A(5))
    match (k) {
        case 0 =>
            let t = x
            let u = t
            u
        case 1 =>
            let t = y
            t
        case _ => y
    }
}

// 'match' branches of different copy types.
func mixedMatch(k: Int64): ToString @local? {
    sink(A(5))
    match (k) {
        case 0 => D(1)
        case 1 => 2
        case _ => true
    }
}

func chooseFinally(x: A @local!, y: A @local!, first: Bool): I @local! {
    try {
        if (first) { x } else { y }
    } finally {
        sink(A(5))
    }
}

func tryFinally(x: A @local!, y: A @local!, first: Bool): I @local! {
    sink(A(5))
    try {
        if (first) { x } else { y }
    } finally {
        trace = trace + 1
    }
}

func nestedTry(x: A @local!, y: A @local!, c: Bool): I @local! {
    sink(A(5))
    try {
        try {
            if (c) { throw Exception("e") }
            x
        } catch (_: Exception) {
            y
        }
    } finally {
        sink(A(5))
    }
}

func returnInTry(x: A @local!, y: A @local!, first: Bool): I @local! {
    sink(A(5))
    try {
        if (first) { return x }
        y
    } finally {
        sink(A(5))
    }
}

func overrideFinally(x: A @local!, y: A @local!): I @local! {
    sink(A(5))
    try {
        x
    } finally {
        return y
    }
}

// 'try' paths of different copy types.
func mixedTry(first: Bool): ToString @local? {
    sink(A(5))
    try {
        if (first) { return D(1) }
        2
    } finally {
        sink(A(5))
    }
}

func mixedCatch(c: Bool): ToString @local? {
    sink(A(5))
    try {
        if (c) { throw Exception("e") }
        D(1)
    } catch (_: Exception) {
        2
    }
}

func check(r: I @local?, expected: Int64, tag: Int64): Int64 {
    if (r.value() != expected) {
        println("FAIL ${tag}: ${r.value()} != ${expected}")
        return 1
    }
    0
}

func checkText(r: ToString @local?, expected: String, tag: Int64): Int64 {
    if (r.toString() != expected) {
        println("FAIL ${tag}: ${r.toString()} != ${expected}")
        return 1
    }
    0
}

// Every result is read only after later calls have opened and closed new regions.
func run(x: A @local!, y: A @local!, k: Int64): Int64 {
    var failed = 0
    let r1 = nestedIf(x, y, true)
    let r2 = forwardedIf(x, y, 0)
    let r3 = mixedIf(true)
    let r4 = mixedNestedIf(false)
    let r5 = nestedMatch(x, y, 0)
    let r6 = forwardedMatch(x, y, 1)
    let r7 = chooseFinally(x, y, false)
    let r8 = nestedTry(x, y, true)
    let r9 = returnInTry(x, y, true)
    let r10 = overrideFinally(x, y)
    let r11 = mixedTry(true)
    let r12 = mixedCatch(true)
    for (i in 0..32) {
        let junk = clobber(1000 + i)
        if (junk.value() != (1000 + i) * 10) { return 99 }
    }
    failed += check(r1, 7, 1)
    failed += check(r2, 7, 2)
    failed += checkText(r3, "D1", 3)
    failed += checkText(r4, "3", 4)
    failed += check(r5, 7, 5)
    failed += check(r6, 9, 6)
    failed += check(r7, 9, 7)
    failed += check(r8, 9, 8)
    failed += check(r9, 7, 9)
    failed += check(r10, 9, 10)
    failed += checkText(r11, "D1", 11)
    failed += checkText(r12, "2", 12)
    let r13 = nestedIf(x, y, false)
    let r14 = mixedIf(false)
    let r15 = mixedNestedIf(true)
    let r16 = mixedBlockIf(true)
    let r17 = mixedBlockIf(false)
    let r18 = forwardedIf(x, y, 1)
    let r19 = forwardedIf(x, y, 2)
    let r20 = nestedMatch(x, y, 1)
    let r21 = forwardedMatch(x, y, 0)
    let r22 = forwardedMatch(x, y, 2)
    let r23 = chooseFinally(x, y, true)
    let r24 = nestedTry(x, y, false)
    let r25 = returnInTry(x, y, false)
    let r26 = mixedTry(false)
    let r27 = mixedCatch(false)
    let r30 = tryFinally(x, y, true)
    let r31 = tryFinally(x, y, false)
    let r28 = mixedMatch(1)
    let r29 = mixedMatch(5)
    for (i in 0..32) {
        let junk = clobber(2000 + i)
        if (junk.value() != (2000 + i) * 10) { return 98 }
    }
    failed += check(r13, 9, 13)
    failed += checkText(r14, "2", 14)
    failed += checkText(r15, "D1", 15)
    failed += checkText(r16, "D1", 16)
    failed += checkText(r17, "2", 17)
    failed += check(r18, 9, 18)
    failed += check(r19, 9, 19)
    failed += check(r20, 9, 20)
    failed += check(r21, 7, 21)
    failed += check(r22, 9, 22)
    failed += check(r23, 7, 23)
    failed += check(r24, 7, 24)
    failed += check(r25, 9, 25)
    failed += checkText(r26, "2", 26)
    failed += checkText(r27, "D1", 27)
    failed += checkText(r28, "2", 28)
    failed += checkText(r29, "true", 29)
    failed += check(r30, 7, 30)
    failed += check(r31, 9, 31)
    failed
}

main(): Int64 {
    let x: A @local! = A(7)
    let y: A @local! = A(9)
    var failed = 0
    for (round in 0..8) {
        failed += run(x, y, round)
        // Each round runs the two 'tryFinally' calls once.
        if (trace != (round + 1) * 2) { println("FAIL 32: trace ${trace}"); return 32 }
    }
    if (failed != 0) { return 1 }
    println("all branches kept their returned boxes")
    0
}
