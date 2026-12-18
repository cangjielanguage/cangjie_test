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
// ASSERT: scan bare:fc;
// ASSERT: scan extarg:ma f;fc;ma g;
// ASSERT: scan lazy:before
// ASSERT: scan lazy:lazy:ma f;fc;ma g;

// TC-EXT-032: trailing lambdas on dynamic callees -- a trailing lambda on
// the bare Extern value and on a dynamic member is one Array<Any> argument;
// a lambda with an Extern-typed parameter dispatches its body operations to
// the runtime when INVOKED
// Spec: TP 3.5 call row ("a trailing lambda is an argument") + lambda row
//   ("The operations in the lambda body run only when the lambda is
//   called"); dev lambdaArgument.cj shape; s_matrix S-036/X-041.
// Intent: (a) bare e { x: Extern<RT> => x.f } traces fc; (the lambda is the
//   sole argument); (b) e.f(e2, { t: Extern<RT> => t.g }, 3) traces ma g;
//   when the lambda runs inside functionCall; (c) a stored lambda's body
//   op runs only at the explicit invoke. Failure signal: eager body
//   evaluation or a missing argument slot.
var gTrace: String = ""

class TlRT <: ForeignRuntime<TlRT> {
    public static func memberAccess(e: Extern<TlRT>, field: String): Extern<TlRT> {
        gTrace += "ma " + field + ";"
        Extern<TlRT>(field.size)
    }
    public static func indexedAccess(e: Extern<TlRT>, i: Any): Extern<TlRT> { Extern<TlRT>(0) }
    public static func memberUpdate(e: Extern<TlRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<TlRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<TlRT>, args: Array<Any>): Extern<TlRT> {
        gTrace += "fc;"
        for (arg in args) {
            match (arg) {
                case f: (Extern<TlRT>) -> Extern<TlRT> => let _ = f(e)
                case _ => ()
            }
        }
        Extern<TlRT>(args.size)
    }
    public static func fromExtern<R>(h: Extern<TlRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<TlRT> { Extern<TlRT>(v) }
}

main(): Int64 {
    let e = TlRT.toExtern<Int64>(0)
    gTrace = "bare:"
    let r1 = e { x: Extern<TlRT> => x.f }
    println(gTrace)
    let _ = r1
    gTrace = "extarg:"
    let _ = e.f(e, { t: Extern<TlRT> => t.g }, 3)
    println(gTrace)
    gTrace = "lazy:"
    let lam = { t: Extern<TlRT> => t.g }
    println("lazy:before:${gTrace}")
    let _ = e.f(lam)
    println("lazy:${gTrace}")
    0
}
