/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-1 unable to infer generic argument
// ASSERT: scan-2 mismatched types

// TC-EXT-008a: a conversion inside an INVARIANT generic type argument needs
// explicit type arguments, and an existing array is NOT converted even where
// the solver would accept a literal
// Spec: ARCH 4.1.2 ("The check of the argument rejects ints with mismatched
//   types"); TP 3.8 firstOfPairs example; s_matrix S-068/S-071.
// Intent: firstOfPairs([("a", 1)]) fails (unable to infer); the existing
//   arrays ints into Array<Extern<RT>> parameters of TWO shapes (plain and
//   through the generic call) fail with mismatched types. Failure signal:
//   any of the three accepted.
class QuietRT <: ForeignRuntime<QuietRT> {
    public static func memberAccess(e: Extern<QuietRT>, field: String): Extern<QuietRT> { throw ExternMemberAccessException("unused") }
    public static func indexedAccess(e: Extern<QuietRT>, i: Any): Extern<QuietRT> { throw ExternIndexedAccessException("unused") }
    public static func memberUpdate(e: Extern<QuietRT>, f: String, v: Any): Unit { throw ExternMemberAccessException("unused") }
    public static func indexedUpdate(e: Extern<QuietRT>, i: Any, v: Any): Unit { throw ExternIndexedAccessException("unused") }
    public static func functionCall(e: Extern<QuietRT>, args: Array<Any>): Extern<QuietRT> { throw ExternFunctionAccessException("unused") }
    public static func fromExtern<R>(h: Extern<QuietRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<QuietRT> { Extern<QuietRT>(v) }
}

func firstOfPairs<T>(p: Array<(T, Extern<QuietRT>)>): T {
    p[0][0]
}

func arrParam(p: Array<Extern<QuietRT>>): Int64 {
    0
}

func genParam<T>(p: Array<Extern<QuietRT>>, x: T): T {
    x
}

main(): Int64 {
    let ints = [1, 2]
    let r0 = firstOfPairs([("a", 1)])
    let r1 = arrParam(ints)
    let r2 = genParam(ints, 0)
    0
}
