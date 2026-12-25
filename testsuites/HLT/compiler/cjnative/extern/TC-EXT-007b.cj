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
// ASSERT: scan-1 picked:Extern;
// ASSERT: scan-not picked:Any;
// ASSERT: scan-2 conv;
// ASSERT: scan mixed:conv;

// TC-EXT-007b: the more specific Extern candidate wins over Any with the
// literal converted, and a mixed multi-parameter set converts only the
// parameters that need it
// Spec: ARCH 3.2.1 example m(1) (calls m(p: Extern<RT>), more specific than
//   Any; 1 will be converted); TP 3.4 bullets 2-3.
// Intent: (a) m(1) over m(Any)/m(Extern) selects the Extern candidate
//   (logged exactly once, the Any candidate never runs) and converts 1;
//   (b) h(1, "s") over h(Extern, String) converts ONLY the first argument
//   (one conv marker). Failure signal: the Any candidate running or a
//   String-side conversion.
var gTrace: String = ""

class MarkRT <: ForeignRuntime<MarkRT> {
    public static func memberAccess(e: Extern<MarkRT>, field: String): Extern<MarkRT> { throw ExternMemberAccessException("unused") }
    public static func indexedAccess(e: Extern<MarkRT>, i: Any): Extern<MarkRT> { throw ExternIndexedAccessException("unused") }
    public static func memberUpdate(e: Extern<MarkRT>, f: String, v: Any): Unit { throw ExternMemberAccessException("unused") }
    public static func indexedUpdate(e: Extern<MarkRT>, i: Any, v: Any): Unit { throw ExternIndexedAccessException("unused") }
    public static func functionCall(e: Extern<MarkRT>, args: Array<Any>): Extern<MarkRT> { throw ExternFunctionAccessException("unused") }
    public static func fromExtern<R>(h: Extern<MarkRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<MarkRT> {
        gTrace += "conv;"
        Extern<MarkRT>(v)
    }
}

func m(p: Any): Int64 {
    gTrace += "picked:Any;"
    0
}

func m(p: Extern<MarkRT>): Int64 {
    gTrace += "picked:Extern;"
    0
}

func h(p: Extern<MarkRT>, s: String): Int64 {
    0
}

main(): Int64 {
    gTrace = ""
    let r = m(1)
    println(gTrace)
    gTrace = "mixed:"
    let r2 = h(1, "s")
    println(gTrace)
    0
}
