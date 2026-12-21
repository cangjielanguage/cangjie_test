// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for a generic enum whose associated value uses a type argument other than the first one: the
// associated value must be scanned by GC and read back according to the type argument it really uses.
// EXEC: %compiler %cmp_opt %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan second-ref=alive:hello
// ASSERT: scan third-ref=alive:hello
// ASSERT: scan anti-second-ref=alive:hello
// ASSERT: scan second-nonref=305419896
// ASSERT: scan first-ref=alive:hello
// ASSERT: scan first-nonref=305419896
// ASSERT: scan second-empty=empty
// ASSERT: scan third-empty=empty
// ASSERT: scan anti-second-empty=empty
// ASSERT: scan first-empty=empty

import std.ref.*
import std.runtime.*

class BoxedStr {
    var s: String
    init(s: String) { this.s = s }
}

// The associated value only uses the second type argument.
enum Second<A, B> {
    | Empty
    | Value(B)
}

// The associated value only uses the third type argument.
enum Third<A, B, C> {
    | Empty
    | Value(C)
}

// The constructor with the associated value comes first, and the associated value only uses the second type argument.
enum AntiSecond<A, B> {
    | Value(B)
    | Empty
}

// The associated value only uses the first type argument.
enum First<A, B> {
    | Empty
    | Value(A)
}

// The object is created here, so that the enum in the array holds its only strong reference when GC runs.
func keepSecondRef<A, B>(make: () -> B): (Array<Second<A, B>>, WeakRef<B>) where B <: Object {
    let b = make()
    return (Array<Second<A, B>>(4, repeat: Second<A, B>.Value(b)), WeakRef<B>(b, CleanupPolicy.EAGER))
}

func aliveInSecond<A, B>(arr: Array<Second<A, B>>, weak: WeakRef<B>): Bool where B <: Object {
    gc(heavy: true)
    return match (arr[2]) {
        case Value(v) => weak.value.isSome() && (v as BoxedStr).getOrThrow().s == "hello"
        case Empty => false
    }
}

func keepThirdRef<A, B, C>(make: () -> C): (Array<Third<A, B, C>>, WeakRef<C>) where C <: Object {
    let c = make()
    return (Array<Third<A, B, C>>(4, repeat: Third<A, B, C>.Value(c)), WeakRef<C>(c, CleanupPolicy.EAGER))
}

func aliveInThird<A, B, C>(arr: Array<Third<A, B, C>>, weak: WeakRef<C>): Bool where C <: Object {
    gc(heavy: true)
    return match (arr[2]) {
        case Value(v) => weak.value.isSome() && (v as BoxedStr).getOrThrow().s == "hello"
        case Empty => false
    }
}

func keepAntiSecondRef<A, B>(make: () -> B): (Array<AntiSecond<A, B>>, WeakRef<B>) where B <: Object {
    let b = make()
    return (Array<AntiSecond<A, B>>(4, repeat: AntiSecond<A, B>.Value(b)), WeakRef<B>(b, CleanupPolicy.EAGER))
}

func aliveInAntiSecond<A, B>(arr: Array<AntiSecond<A, B>>, weak: WeakRef<B>): Bool where B <: Object {
    gc(heavy: true)
    return match (arr[2]) {
        case Value(v) => weak.value.isSome() && (v as BoxedStr).getOrThrow().s == "hello"
        case Empty => false
    }
}

func keepFirstRef<A, B>(make: () -> A): (Array<First<A, B>>, WeakRef<A>) where A <: Object {
    let a = make()
    return (Array<First<A, B>>(4, repeat: First<A, B>.Value(a)), WeakRef<A>(a, CleanupPolicy.EAGER))
}

func aliveInFirst<A, B>(arr: Array<First<A, B>>, weak: WeakRef<A>): Bool where A <: Object {
    gc(heavy: true)
    return match (arr[2]) {
        case Value(v) => weak.value.isSome() && (v as BoxedStr).getOrThrow().s == "hello"
        case Empty => false
    }
}

func keepSecond<A, B>(b: B): Array<Second<A, B>> {
    return Array<Second<A, B>>(4, repeat: Second<A, B>.Value(b))
}

func numberInSecond<A>(arr: Array<Second<A, Int64>>): Int64 {
    return match (arr[2]) {
        case Value(v) => v
        case Empty => -1
    }
}

func keepFirst<A, B>(a: A): Array<First<A, B>> {
    return Array<First<A, B>>(4, repeat: First<A, B>.Value(a))
}

func numberInFirst<B>(arr: Array<First<Int64, B>>): Int64 {
    return match (arr[2]) {
        case Value(v) => v
        case Empty => -1
    }
}

// The Empty constructor has no associated value, so reading it back must not go through the payload path.
func emptyInSecond<A, B>(): Bool {
    let arr = Array<Second<A, B>>(4, repeat: Second<A, B>.Empty) // 4: array size, index 2 is a middle element
    gc(heavy: true)
    return match (arr[2]) {
        case Empty => true
        case Value(_) => false
    }
}

func emptyInThird<A, B, C>(): Bool {
    let arr = Array<Third<A, B, C>>(4, repeat: Third<A, B, C>.Empty) // 4: array size, index 2 is a middle element
    gc(heavy: true)
    return match (arr[2]) {
        case Empty => true
        case Value(_) => false
    }
}

// The constructor without associated value is the second one here, so the enum tag differs from Second.
func emptyInAntiSecond<A, B>(): Bool {
    let arr = Array<AntiSecond<A, B>>(4, repeat: AntiSecond<A, B>.Empty) // 4: array size, index 2 is a middle element
    gc(heavy: true)
    return match (arr[2]) {
        case Empty => true
        case Value(_) => false
    }
}

func emptyInFirst<A, B>(): Bool {
    let arr = Array<First<A, B>>(4, repeat: First<A, B>.Empty) // 4: array size, index 2 is a middle element
    gc(heavy: true)
    return match (arr[2]) {
        case Empty => true
        case Value(_) => false
    }
}

main(): Int64 {
    var failed = 0
    let (secondArr, secondWeak) = keepSecondRef<Int64, BoxedStr>({ => BoxedStr("hello") })
    if (aliveInSecond(secondArr, secondWeak)) {
        println("second-ref=alive:${secondWeak.value.getOrThrow().s}")
    } else {
        println("second-ref=collected")
        failed += 1
    }
    let (thirdArr, thirdWeak) = keepThirdRef<Int64, Bool, BoxedStr>({ => BoxedStr("hello") })
    if (aliveInThird(thirdArr, thirdWeak)) {
        println("third-ref=alive:${thirdWeak.value.getOrThrow().s}")
    } else {
        println("third-ref=collected")
        failed += 1
    }
    let (antiArr, antiWeak) = keepAntiSecondRef<Int64, BoxedStr>({ => BoxedStr("hello") })
    if (aliveInAntiSecond(antiArr, antiWeak)) {
        println("anti-second-ref=alive:${antiWeak.value.getOrThrow().s}")
    } else {
        println("anti-second-ref=collected")
        failed += 1
    }
    let secondNonRef = numberInSecond(keepSecond<BoxedStr, Int64>(0x12345678))
    println("second-nonref=${secondNonRef}")
    if (secondNonRef != 0x12345678) {
        failed += 1
    }
    let (firstArr, firstWeak) = keepFirstRef<BoxedStr, Int64>({ => BoxedStr("hello") })
    if (aliveInFirst(firstArr, firstWeak)) {
        println("first-ref=alive:${firstWeak.value.getOrThrow().s}")
    } else {
        println("first-ref=collected")
        failed += 1
    }
    let firstNonRef = numberInFirst(keepFirst<Int64, BoxedStr>(0x12345678))
    println("first-nonref=${firstNonRef}")
    if (firstNonRef != 0x12345678) {
        failed += 1
    }
    // Both type argument orders are checked, so that the empty case is not silently judged by the first one.
    if (emptyInSecond<Int64, BoxedStr>() && emptyInSecond<BoxedStr, Int64>()) {
        println("second-empty=empty")
    } else {
        println("second-empty=associated-value")
        failed += 1
    }
    if (emptyInThird<Int64, Bool, BoxedStr>() && emptyInThird<BoxedStr, Bool, Int64>()) {
        println("third-empty=empty")
    } else {
        println("third-empty=associated-value")
        failed += 1
    }
    if (emptyInAntiSecond<Int64, BoxedStr>() && emptyInAntiSecond<BoxedStr, Int64>()) {
        println("anti-second-empty=empty")
    } else {
        println("anti-second-empty=associated-value")
        failed += 1
    }
    if (emptyInFirst<Int64, BoxedStr>() && emptyInFirst<BoxedStr, Int64>()) {
        println("first-empty=empty")
    } else {
        println("first-empty=associated-value")
        failed += 1
    }
    return failed
}
