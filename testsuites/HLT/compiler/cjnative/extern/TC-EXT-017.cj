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
// ASSERT: scan blocks-done

import std.sync.*

// TC-EXT-017: a match, a try, an unsafe block, and a synchronized block
// whose value is expected as Extern<RT> type-check on their own and convert
// as a whole
// Spec: TP 3.3 table row ("if, match, try, and expressions such as unsafe
//   and synchronized blocks, converted as a whole"); s_matrix S-018.
// Intent: four block expressions each contribute exactly one whole-value
//   conversion. Failure signal: per-branch conversions or missing ones.
var gConvs: Int64 = 0

class BlkRT <: ForeignRuntime<BlkRT> {
    public static func memberAccess(e: Extern<BlkRT>, field: String): Extern<BlkRT> { Extern<BlkRT>(0) }
    public static func indexedAccess(e: Extern<BlkRT>, i: Any): Extern<BlkRT> { Extern<BlkRT>(0) }
    public static func memberUpdate(e: Extern<BlkRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<BlkRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<BlkRT>, args: Array<Any>): Extern<BlkRT> { Extern<BlkRT>(0) }
    public static func fromExtern<R>(h: Extern<BlkRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<BlkRT> {
        gConvs += 1
        Extern<BlkRT>(v)
    }
}

main(): Int64 {
    let lk = Mutex()
    let x = 1
    let m: Extern<BlkRT> = match (x) {
        case 0 => 1
        case _ => 2
    }
    let t: Extern<BlkRT> = try {
        x
    } catch (_: Exception) {
        3
    }
    let u: Extern<BlkRT> = unsafe {
        4
    }
    let sy: Extern<BlkRT> = synchronized(lk) {
        5
    }
    println("blocks-done:${gConvs}")
    0
}
