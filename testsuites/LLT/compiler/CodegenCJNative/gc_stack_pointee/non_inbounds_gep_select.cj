// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A reference selected through a non-inbounds GEP must remain live across a
// safepoint. Reusing its pre-GC address in the next iteration can crash.
// EXEC-PIPE: %compiler %warnOffAll %cmp_opt %enableO2 -o %output %f
// RUN-EXEC-PIPE: %run %run_opt %output %run_args

import std.runtime.*

public class Box {
    public var v: Int64
    public init(x: Int64) { v = x }
}

public class TwoFields {
    public var f1: Box
    public var f2: Box
    public init(a: Box, b: Box) { f1 = a; f2 = b }
}

public open class Touch {
    public open func poke(x: Int64, target: TwoFields): Unit {
        if (x == 999999) { println("poke") } // 999999 keeps the branch alive without executing it.
        if (x == 0) {
            gc(heavy: true)
            target.f2 = Box(999) // 999 replaces the field after the first read.
            for (k in 0..50000) { // 50000 allocations encourage reuse of reclaimed memory.
                let _ = Array<Int64>(16, {_ => 0x4141414141414141}) // 16 elements of 0x4141414141414141.
            }
            gc(heavy: true)
            for (k in 0..50000) { // 50000 allocations make a stale read deterministic.
                let _ = Array<Int64>(16, {_ => 0x4242424242424242}) // 16 elements of 0x4242424242424242.
            }
        }
    }
}

public open class Tester {
    public open func readMixedSafepoint(cond: Bool, o2: TwoFields, b1: Box, tr: Touch, n: Int64): Int64 {
        let localObj = TwoFields(b1, b1)
        var sum: Int64 = 0
        for (i in 0..n) {
            let b: Box = if (cond) { localObj.f1 } else { o2.f2 }
            tr.poke(i, o2)
            sum += b.v
        }
        return sum
    }
}

public class SubTester <: Tester {
    public override func readMixedSafepoint(cond: Bool, o2: TwoFields, b1: Box, tr: Touch, n: Int64): Int64 { return 0 }
}

func allocTarget(): TwoFields {
    var keep: TwoFields = TwoFields(Box(0), Box(1))
    for (k in 0..5000) { // 5000 allocations prevent simple lifetime folding.
        let cur = TwoFields(Box(11), Box(22)) // 11 and 22 are the candidate field values.
        if (k == 2500) { keep = cur } // 2500 retains one object in the middle of the loop.
    }
    return keep
}

main(args: Array<String>): Int64 {
    let t: Tester = if (args.size > 100) { SubTester() } else { Tester() } // 100 keeps virtual dispatch alive.
    let tr = Touch()
    let b1 = Box(11) // 11 is the alternate select input.
    let o2 = allocTarget()
    let res = t.readMixedSafepoint(false, o2, b1, tr, 5) // 5 iterations read 22 once and 999 four times.
    if (res != 4018) { // 4018 is the expected sum.
        return 1
    }
    return 0
}
