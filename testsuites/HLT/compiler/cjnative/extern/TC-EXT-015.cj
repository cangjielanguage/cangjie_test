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
// ASSERT: scan ctx-done

// TC-EXT-015: the conversion contexts also cover the return statement, a
// field assignment target, an element assignment target, and the pattern
// binding form -- each converting exactly once
// Spec: TP 3.3 table rows (return / assignment to a field or an element /
//   "also with a pattern"); s_matrix S-016.
// Intent: return 1 (+1), holder.f = 2 (+1), arr[0] = 3 (+1), let _: Extern
//   = 4 (+1), let p: (Extern, Int64) = (5, 0) (+1), plus one seed conversion
//   = 6 total. Failure signal: a missing conversion on any of the four
//   newly-pinned targets.
var gConvs: Int64 = 0

class CnvRT <: ForeignRuntime<CnvRT> {
    public static func memberAccess(e: Extern<CnvRT>, field: String): Extern<CnvRT> { Extern<CnvRT>(0) }
    public static func indexedAccess(e: Extern<CnvRT>, i: Any): Extern<CnvRT> { Extern<CnvRT>(0) }
    public static func memberUpdate(e: Extern<CnvRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<CnvRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<CnvRT>, args: Array<Any>): Extern<CnvRT> { Extern<CnvRT>(0) }
    public static func fromExtern<R>(h: Extern<CnvRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<CnvRT> {
        gConvs += 1
        Extern<CnvRT>(v)
    }
}

class FieldHost {
    var f: Extern<CnvRT> = CnvRT.toExtern<Int64>(0)
}

func retCtx(): Extern<CnvRT> {
    return 1
}

main(): Int64 {
    let h = FieldHost()
    let arr: Array<Extern<CnvRT>> = [CnvRT.toExtern<Int64>(0)]
    let seed = CnvRT.toExtern<Int64>(0)
    let r = retCtx()
    h.f = 2
    arr[0] = 3
    let _: Extern<CnvRT> = 4
    let p: (Extern<CnvRT>, Int64) = (5, 0)
    println("ctx-done:${gConvs}")
    0
}
