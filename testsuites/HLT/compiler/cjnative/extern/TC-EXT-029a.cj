/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-2 expected 'const' expression

// TC-EXT-029a: the Extern constructor and getPayload inside const code
// follow the ORDINARY const rules -- they are not const-evaluable, so the
// ordinary const diagnostics fire (not the extern-specific ones)
// Spec: TP 3.9 ("The Extern<T> constructor and getPayload are subject to
//   the ordinary const rules and cannot be called inside const code");
//   s_matrix S-079.
// Intent: constructing Extern<RT> and calling getPayload inside a const
//   function each produce the ordinary const-context diagnostics (both end
//   with "not allowed in 'const' code"). Failure signal: acceptance or an
//   extern-specific wording.
class CRT <: ForeignRuntime<CRT> {
    public static func memberAccess(e: Extern<CRT>, field: String): Extern<CRT> { Extern<CRT>(0) }
    public static func indexedAccess(e: Extern<CRT>, i: Any): Extern<CRT> { Extern<CRT>(0) }
    public static func memberUpdate(e: Extern<CRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<CRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<CRT>, args: Array<Any>): Extern<CRT> { Extern<CRT>(0) }
    public static func fromExtern<R>(h: Extern<CRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<CRT> { Extern<CRT>(v) }
}

const func badCtor(): Int64 {
    let c = Extern<CRT>(1)
    0
}

const func badPayload(e: Extern<CRT>): Int64 {
    let p = Extern.getPayload(e)
    0
}

main(): Int64 {
    let e = CRT.toExtern<Int64>(0)
    let r = badCtor()
    let r2 = badPayload(e)
    0
}
