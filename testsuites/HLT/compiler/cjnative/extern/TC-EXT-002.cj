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
// ASSERT: scan-10 conv;
// ASSERT: scan after-init=1
// ASSERT: scan after-reachable=10
// ASSERT: scan after-skipped=10

// TC-EXT-002: an inserted toExtern runs EXACTLY once per evaluation of the
// converted expression; untaken branches and unused ?? fallbacks run zero
// Spec: ARCH 3.2.1 conversion contexts (nine contexts); TP 3.3 "runs once per
// evaluation / skipped in an untaken branch or an unused ?? fallback".
// Intent: Pins the conversion-count invariant: the eight reachable contexts
//   (initializer, assignment, call argument, last expression, default
//   parameter, two array literal elements, tuple element, block expression)
//   plus the ?? fallback taken on a Some-free option = 9 conversions total;
//   the false branch and the taken-Some ?? add none. Failure signal: any
//   double conversion or an unskipped untaken-branch conversion changes the
//   printed counters.

var gConvs: Int64 = 0

class CountRT <: ForeignRuntime<CountRT> {
    public static func memberAccess(e: Extern<CountRT>, field: String): Extern<CountRT> {
        throw ExternMemberAccessException("unused")
    }
    public static func indexedAccess(e: Extern<CountRT>, i: Any): Extern<CountRT> {
        throw ExternIndexedAccessException("unused")
    }
    public static func memberUpdate(e: Extern<CountRT>, f: String, v: Any): Unit {
        throw ExternMemberAccessException("unused")
    }
    public static func indexedUpdate(e: Extern<CountRT>, i: Any, v: Any): Unit {
        throw ExternIndexedAccessException("unused")
    }
    public static func functionCall(e: Extern<CountRT>, args: Array<Any>): Extern<CountRT> {
        throw ExternFunctionAccessException("unused")
    }
    public static func fromExtern<R>(h: Extern<CountRT>): R {
        (Extern.getPayload(h) as R).getOrThrow()
    }
    public static func toExtern<R>(v: R): Extern<CountRT> {
        gConvs += 1
        println("conv;")
        Extern<CountRT>(v)
    }
}

func sink(p: Extern<CountRT>): Int64 {
    0
}

func lastExpr(): Extern<CountRT> {
    7
}

func defaultArg(p!: Extern<CountRT> = 11): Int64 {
    0
}

main(): Int64 {
    let a: Extern<CountRT> = 1
    println("after-init=${gConvs}")
    var w: Extern<CountRT> = a
    w = 8
    let b = sink(2)
    let c = lastExpr()
    let d = defaultArg()
    let arr: Array<Extern<CountRT>> = [3, "s"]
    let tpl: (Extern<CountRT>, Int64) = (4, 1)
    let blk: Extern<CountRT> = if (gConvs > 0) { 5 } else { 6 }
    let opt: ?Extern<CountRT> = None
    let usedFallback = opt ?? 12
    println("after-reachable=${gConvs}")
    if (false) {
        let skipped: Extern<CountRT> = 100
        println("never")
    }
    let opt2: ?Extern<CountRT> = Some(a)
    let takenSome = opt2 ?? 13
    println("after-skipped=${gConvs}")
    0
}
