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
// ASSERT: scan spawn:ma f;fc;
// ASSERT: scan spawn-done

// TC-EXT-047: a dynamic operation inside a spawn body dispatches to the
// runtime when the spawned thread executes
// Spec: TP 3.5 ("Exercise dynamic operations in ... spawn ... blocks");
//   s_matrix X-001.
// Intent: the spawn body's dynamic member access and call both trace after
//   the future completes. Failure signal: a missing dispatch or a compile
//   rejection of the spawn host.
import std.sync.*

var gTrace: String = ""

class SpRT <: ForeignRuntime<SpRT> {
    public static func memberAccess(e: Extern<SpRT>, field: String): Extern<SpRT> {
        gTrace += "ma " + field + ";"
        Extern<SpRT>(0)
    }
    public static func indexedAccess(e: Extern<SpRT>, i: Any): Extern<SpRT> { Extern<SpRT>(0) }
    public static func memberUpdate(e: Extern<SpRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<SpRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<SpRT>, args: Array<Any>): Extern<SpRT> {
        gTrace += "fc;"
        Extern<SpRT>(0)
    }
    public static func fromExtern<R>(h: Extern<SpRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<SpRT> { Extern<SpRT>(v) }
}

main(): Int64 {
    let e = SpRT.toExtern<Int64>(0)
    gTrace = "spawn:"
    let fut = spawn {
        let _ = e.f(1)
    }
    fut.get()
    println("spawn:" + gTrace)
    println("spawn-done")
    0
}
