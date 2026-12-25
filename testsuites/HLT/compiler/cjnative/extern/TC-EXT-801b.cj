/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-1 implicit conversion to 'Extern' is not allowed in 'const' code
// ASSERT: scan-1 dynamic operation on 'Extern' is not allowed in 'const' code

// TC-EXT-801b: implicit conversions and dynamic operations are rejected in
// const code with the two dedicated diagnostics
// Spec: TP 3.9 const paragraph + 3.10 diagnostics table rows 1-2; ARCH
//   4.1.4 (sema_extern_conversion_in_const / sema_extern_operation_in_const);
//   s_matrix S-077/S-078.
// Intent: inside a const function body, an implicit conversion to Extern and
//   a dynamic member access each report their dedicated diagnostic exactly
//   once. Failure signal: a missing report or a wrong wording.
class CTRT <: ForeignRuntime<CTRT> {
    public static func memberAccess(e: Extern<CTRT>, field: String): Extern<CTRT> { Extern<CTRT>(0) }
    public static func indexedAccess(e: Extern<CTRT>, i: Any): Extern<CTRT> { Extern<CTRT>(0) }
    public static func memberUpdate(e: Extern<CTRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<CTRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<CTRT>, args: Array<Any>): Extern<CTRT> { Extern<CTRT>(0) }
    public static func fromExtern<R>(h: Extern<CTRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<CTRT> { Extern<CTRT>(v) }
}

const func bad(e: Extern<CTRT>, x: Int64): Extern<CTRT> {
    let c: Extern<CTRT> = x
    let _ = e.g
    e
}

main(): Int64 {
    let e = CTRT.toExtern<Int64>(0)
    let r = bad(e, 1)
    0
}
