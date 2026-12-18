/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-2 cannot convert an integer literal to type
// ASSERT: scan-3 mismatched types

// TC-EXT-005: a type that only CONTAINS Extern<T> allows no implicit
// conversion outside the literal and block contexts
// Spec: ARCH 3.2.1 "A type that only contains it, such as ?Extern<T>,
// Array<Extern<T>> or () -> Extern<T>, allows no conversion" + examples
// 352-357; TP 3.3 rejected list.
// Intent: Pins the five forbidden conversion targets: an Option element
//   initializer, an Option parameter call, an existing-array assignment, a
//   function-type variable, and a direct extern-to-payload take-back — each
//   reports "mismatched types" exactly once (five total). Failure signal: a
//   missing or extra rejection changes the count.

class QuietRT <: ForeignRuntime<QuietRT> {
    public static func memberAccess(e: Extern<QuietRT>, field: String): Extern<QuietRT> {
        throw ExternMemberAccessException("unused")
    }
    public static func indexedAccess(e: Extern<QuietRT>, i: Any): Extern<QuietRT> {
        throw ExternIndexedAccessException("unused")
    }
    public static func memberUpdate(e: Extern<QuietRT>, f: String, v: Any): Unit {
        throw ExternMemberAccessException("unused")
    }
    public static func indexedUpdate(e: Extern<QuietRT>, i: Any, v: Any): Unit {
        throw ExternIndexedAccessException("unused")
    }
    public static func functionCall(e: Extern<QuietRT>, args: Array<Any>): Extern<QuietRT> {
        throw ExternFunctionAccessException("unused")
    }
    public static func fromExtern<R>(h: Extern<QuietRT>): R {
        (Extern.getPayload(h) as R).getOrThrow()
    }
    public static func toExtern<R>(v: R): Extern<QuietRT> {
        Extern<QuietRT>(v)
    }
}

func optParam(q: ?Extern<QuietRT>): Int64 {
    0
}

func fnParam(): Int64 {
    0
}

main(): Int64 {
    let e = QuietRT.toExtern<Int64>(0)
    let ints: Array<Int64> = [1, 2]

    let o: ?Extern<QuietRT> = 1
    let r1 = optParam(1)
    let arr: Array<Extern<QuietRT>> = ints
    let fn: () -> Extern<QuietRT> = fnParam
    let i: Int64 = e
    0
}
