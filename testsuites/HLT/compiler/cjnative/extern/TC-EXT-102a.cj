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
// ASSERT: scan bin1:ma +;fc;|END
// ASSERT: scan bin2:ma *;fc;|END
// ASSERT: scan un1:ma -;fc;|END
// ASSERT: scan shift:ma <<;fc;|END

// TC-EXT-102a: operators on an Extern value lower to dynamic calls of the
// operator members; unary operators call with an empty argument array
// Spec: ARCH 4.1.3 operators note (e1 + e2 -> e1.+(e2), -e -> e.-()); TP 3.5
//   operators row.
// Intent: e + 1 traces ma +;fc; e * 2 traces ma *;fc; -e traces ma -;fc;
//   e << 1 traces ma <<;fc;. Failure signal: a missing operator-member call
//   or a non-dynamic resolution.
var gTrace: String = ""

class LogRT <: ForeignRuntime<LogRT> {
    public static func memberAccess(e: Extern<LogRT>, field: String): Extern<LogRT> {
        gTrace += "ma " + field + ";"
        Extern<LogRT>(0)
    }
    public static func indexedAccess(e: Extern<LogRT>, i: Any): Extern<LogRT> { Extern<LogRT>(0) }
    public static func memberUpdate(e: Extern<LogRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<LogRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<LogRT>, args: Array<Any>): Extern<LogRT> {
        gTrace += "fc;"
        Extern<LogRT>(0)
    }
    public static func fromExtern<R>(h: Extern<LogRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<LogRT> { Extern<LogRT>(v) }
}

main(): Int64 {
    let e = LogRT.toExtern<Int64>(0)
    gTrace = "bin1:"
    let _ = e + 1
    println(gTrace + "|END")
    gTrace = "bin2:"
    let _ = e * 2
    println(gTrace + "|END")
    gTrace = "un1:"
    let _ = -e
    println(gTrace + "|END")
    gTrace = "shift:"
    let _ = e << 1
    println(gTrace + "|END")
    0
}
