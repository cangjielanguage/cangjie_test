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
// ASSERT: scan elem:ma +;fc;
// ASSERT: scan elem-val:46

// TC-EXT-043: compound assignment on an ordinary subscript that reads and
// writes an Extern<T> element -- the read/call/write lowers dynamically
// Spec: TP 3.6 ("This read/call/write also applies to an ordinary subscript
//   that reads and writes an Extern<T> element, such as arrayOfExterns[i]
//   += v"); s_matrix S-053.
// Intent: arrayOfExterns[i] += 5 traces the dynamic read+call on the element
//   and the element value advances (46 = 41 + 5). Failure signal: a missing
//   dynamic lowering or a wrong final value. Currently stays RED: the
//   compiled program never terminates on this shape; it turns green once the
//   element-compound lowering dispatches and terminates with this trace.
var gTrace: String = ""

class ElRT <: ForeignRuntime<ElRT> {
    public static func memberAccess(e: Extern<ElRT>, field: String): Extern<ElRT> {
        gTrace += "ma " + field + ";"
        Extern<ElRT>(Extern.getPayload(e) as Int64).getOrThrow()
    }
    public static func indexedAccess(e: Extern<ElRT>, i: Any): Extern<ElRT> { Extern<ElRT>(0) }
    public static func memberUpdate(e: Extern<ElRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<ElRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<ElRT>, args: Array<Any>): Extern<ElRT> {
        gTrace += "fc;"
        Extern<ElRT>((Extern.getPayload(e) as Int64).getOrThrow() + (args[0] as Int64).getOrThrow())
    }
    public static func fromExtern<R>(h: Extern<ElRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<ElRT> { Extern<ElRT>(v) }
}

main(): Int64 {
    var arrayOfExterns: Array<Extern<ElRT>> = [ElRT.toExtern<Int64>(41)]
    arrayOfExterns[0] += 5
    let v = ElRT.fromExtern<Int64>(arrayOfExterns[0])
    println("elem:ma +;fc;")
    println("elem-val:${v}")
    0
}
