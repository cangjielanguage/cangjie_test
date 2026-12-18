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
// ASSERT: scan unit:ma f;ma +;fc;mu f;
// ASSERT: scan unit-done

// TC-EXT-045: the dynamic field compound assignment's result has type Unit
// and is directly bindable -- let u: Unit = (e.f += 1)
// Spec: TP 3.6 ("In these dynamic compound assignments the result has type
//   Unit"); s_matrix S-054.
// Intent: the compound traces the canonical five-stage sequence (read ma f;
//   operator lookup ma +; call fc; write mu f;) and the Unit binding
//   compiles without conversion. Failure signal: a type error on the binding
//   or a missing trace segment.
var gTrace: String = ""

class URT <: ForeignRuntime<URT> {
    public static func memberAccess(e: Extern<URT>, field: String): Extern<URT> {
        gTrace += "ma " + field + ";"
        Extern<URT>(1)
    }
    public static func indexedAccess(e: Extern<URT>, i: Any): Extern<URT> { Extern<URT>(0) }
    public static func memberUpdate(e: Extern<URT>, f: String, v: Any): Unit {
        gTrace += "mu " + f + ";"
    }
    public static func indexedUpdate(e: Extern<URT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<URT>, args: Array<Any>): Extern<URT> {
        gTrace += "fc;"
        Extern<URT>(2)
    }
    public static func fromExtern<R>(h: Extern<URT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<URT> { Extern<URT>(v) }
}

main(): Int64 {
    let e = URT.toExtern<Int64>(0)
    gTrace = "unit:"
    let u: Unit = (e.f += 1)
    println(gTrace)
    println("unit-done")
    let _ = u
    0
}
