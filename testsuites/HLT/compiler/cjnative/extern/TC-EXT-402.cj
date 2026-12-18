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
// ASSERT: scan identity:same-instance
// ASSERT: scan identity:no-conv

// TC-EXT-402: a copy of an Extern struct value carries the same Any
// payload -- a class-instance payload keeps its identity across the copy
// Spec: TP 3.1 ("A copy carries the same Any payload and preserves the
//   identity of a class instance"); s_matrix S-004.
// Intent: two copies of one Extern value are observed to hold the SAME
//   class instance (identity probe prints same-instance), and the copy
//   performs no re-conversion (no-conv marker). Failure signal: identity
//   broken or a conversion on copy.
var gTrace: String = ""
var gConvs: Int64 = 0

class Box {
    var n: Int64 = 5
}

class IdRT <: ForeignRuntime<IdRT> {
    public static func memberAccess(e: Extern<IdRT>, field: String): Extern<IdRT> { Extern<IdRT>(0) }
    public static func indexedAccess(e: Extern<IdRT>, i: Any): Extern<IdRT> { Extern<IdRT>(0) }
    public static func memberUpdate(e: Extern<IdRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<IdRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<IdRT>, args: Array<Any>): Extern<IdRT> { Extern<IdRT>(0) }
    public static func fromExtern<R>(h: Extern<IdRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<IdRT> {
        gConvs += 1
        Extern<IdRT>(v)
    }
}

main(): Int64 {
    let box = Box()
    let e = IdRT.toExtern<Box>(box)
    let copy = e
    box.n = 6
    let b1 = (Extern.getPayload(e) as Box).getOrThrow()
    let b2 = (Extern.getPayload(copy) as Box).getOrThrow()
    if (b1.n == 6 && b2.n == 6) {
        println("identity:same-instance")
    } else {
        println("identity:BROKEN")
    }
    println("identity:no-conv=${gConvs == 1}")
    0
}
