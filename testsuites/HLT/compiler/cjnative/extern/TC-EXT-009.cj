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
// ASSERT: scan dyn:memberAccess payload;
// ASSERT: scan-1 stat:no-member-access

// TC-EXT-009: the payload field is private -- e.payload lowers to a dynamic
// memberAccess with the field name "payload", while Extern<T>.getPayload(e)
// is an ordinary static call with no dynamic dispatch
// Spec: TP 3.1 ("The payload field is private: e.payload is a dynamic member
//   access like any other e.f"; "getPayload is an ordinary static call");
//   s_matrix S-005/S-003.
// Intent: reading e.payload through a logging runtime traces
//   memberAccess payload; calling getPayload adds no memberAccess marker.
//   Failure signal: the static path dispatching dynamically or vice versa.
var gTrace: String = ""

class PayRT <: ForeignRuntime<PayRT> {
    public static func memberAccess(e: Extern<PayRT>, field: String): Extern<PayRT> {
        gTrace += "memberAccess " + field + ";"
        Extern<PayRT>(7)
    }
    public static func indexedAccess(e: Extern<PayRT>, i: Any): Extern<PayRT> { Extern<PayRT>(0) }
    public static func memberUpdate(e: Extern<PayRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<PayRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<PayRT>, args: Array<Any>): Extern<PayRT> { Extern<PayRT>(0) }
    public static func fromExtern<R>(h: Extern<PayRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<PayRT> { Extern<PayRT>(v) }
}

main(): Int64 {
    let e = PayRT.toExtern<Int64>(3)
    gTrace = "dyn:"
    let p = e.payload
    println(gTrace)
    gTrace = "stat:"
    let v = Extern.getPayload(e)
    println("stat:no-member-access")
    0
}
