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
// ASSERT: scan std-sig;
// ASSERT: scan-not other-sig;
// ASSERT: scan-not decoy-sig;

// TC-EXT-302: overloads the runtime additionally declares are NEVER picked
// by the desugaring -- only the seven canonical signatures
// Spec: TP 3.2 "the overloads are never called by the desugaring";
//   s_matrix S-011.
// Intent: the runtime declares memberAccess(String, Int64) and
//   memberAccess(Extern, String, Int64) decoys; a dynamic read traces the
//   canonical marker only, with no decoy/other markers. Failure signal: any
//   decoy marker in the trace.
var gTrace: String = ""

class OLRT <: ForeignRuntime<OLRT> {
    public static func memberAccess(e: Extern<OLRT>, field: String): Extern<OLRT> {
        gTrace += "std-sig;"
        Extern<OLRT>(0)
    }
    public static func memberAccess(field: String, n: Int64): Int64 {
        gTrace += "other-sig;"
        0
    }
    public static func memberAccess(e: Extern<OLRT>, field: String, n: Int64): Extern<OLRT> {
        gTrace += "decoy-sig;"
        Extern<OLRT>(0)
    }
    public static func indexedAccess(e: Extern<OLRT>, i: Any): Extern<OLRT> { Extern<OLRT>(0) }
    public static func memberUpdate(e: Extern<OLRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<OLRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<OLRT>, args: Array<Any>): Extern<OLRT> { Extern<OLRT>(0) }
    public static func fromExtern<R>(h: Extern<OLRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<OLRT> { Extern<OLRT>(v) }
}

main(): Int64 {
    let e = OLRT.toExtern<Int64>(0)
    let _ = e.f
    println(gTrace)
    0
}
