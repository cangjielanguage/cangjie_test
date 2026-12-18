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
// ASSERT: scan-1 meth:Extern;
// ASSERT: scan-not meth:Any;

// TC-EXT-021a: the same ranking rule holds for METHODS -- a receiver with
// m(Any)/m(Extern) overloads selects the Extern candidate for a literal and
// converts it
// Spec: TP 3.4 ("the same holds for methods ..."); s_matrix S-032/S-033.
// Intent: the method trace shows the Extern marker and never the Any
//   marker. Failure signal: a wrong method selection.
var gTrace: String = ""

class RankRT <: ForeignRuntime<RankRT> {
    public static func memberAccess(e: Extern<RankRT>, field: String): Extern<RankRT> { Extern<RankRT>(0) }
    public static func indexedAccess(e: Extern<RankRT>, i: Any): Extern<RankRT> { Extern<RankRT>(0) }
    public static func memberUpdate(e: Extern<RankRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<RankRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<RankRT>, args: Array<Any>): Extern<RankRT> { Extern<RankRT>(0) }
    public static func fromExtern<R>(h: Extern<RankRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<RankRT> { Extern<RankRT>(v) }
}

class Holder2 {
    public func m(p: Any): Int64 {
        gTrace += "meth:Any;"
        0
    }
    public func m(p: Extern<RankRT>): Int64 {
        gTrace += "meth:Extern;"
        0
    }
}

main(): Int64 {
    let h = Holder2()
    gTrace = ""
    let r = h.m(1)
    println(gTrace)
    0
}
