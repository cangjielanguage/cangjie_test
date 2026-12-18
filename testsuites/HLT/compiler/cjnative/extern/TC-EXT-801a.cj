/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan-2 const-ok

// TC-EXT-801a: a const function can accept, bind, and return Extern<T>
// values, and a non-const call site may pass a converted argument
// Spec: TP 3.9 const paragraph; s_matrix S-076/S-080.
// Intent: cf accepts an Extern parameter, binds it locally, returns it; the
//   non-const call site passes the converted literal AND an existing value;
//   both print const-ok. Failure signal: any rejection of the const
//   accept/bind/return surface.
class CTRT <: ForeignRuntime<CTRT> {
    public static func memberAccess(e: Extern<CTRT>, field: String): Extern<CTRT> { Extern<CTRT>(0) }
    public static func indexedAccess(e: Extern<CTRT>, i: Any): Extern<CTRT> { Extern<CTRT>(0) }
    public static func memberUpdate(e: Extern<CTRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<CTRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<CTRT>, args: Array<Any>): Extern<CTRT> { Extern<CTRT>(0) }
    public static func fromExtern<R>(h: Extern<CTRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<CTRT> { Extern<CTRT>(v) }
}

const func cf(e: Extern<CTRT>, x: Int64): Extern<CTRT> {
    let b = e
    b
}

main(): Int64 {
    let e = CTRT.toExtern<Int64>(0)
    let r1 = cf(e, 2)
    let r2 = cf(3, 2)
    println("const-ok")
    println("const-ok")
    0
}
