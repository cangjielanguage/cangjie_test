// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %enableO2 -Woff unused %f -o %output
// EXEC: %compiler %cmp_opt -Os -Woff unused %f -o %n.os
// EXEC: %compiler %cmp_opt -Oz -Woff unused %f -o %n.oz
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// RUN-EXEC-PIPE: %run %run_opt %n.os %run_args 2>&1 | compare %f
// RUN-EXEC-PIPE: %run %run_opt %n.oz %run_args 2>&1 | compare %f
// ASSERT: scan arr: 0
// ASSERT: scan oob: 0
// ASSERT: scan in: 7

const loopThreshold = 100
const outOfBoundsIndex = 100000000000
const loopTripCount = 5
// The loop only reaches i > loopThreshold when n is above loopThreshold + 1.
const readingLoopTripCount = 102
const inBoundsIndex = 0
const inBoundsValue = 7

public open class Tester {
    public open func licmArrayOOB(arr: Array<Int64>, idx: Int64, n: Int64): Int64 {
        var sum = 0
        for (i in 0..n) {
            if (i > loopThreshold && idx >= 0 && idx < arr.size) {
                sum += arr[idx]
            }
        }
        return sum
    }
}

public class SubTester <: Tester {
    public override func licmArrayOOB(arr: Array<Int64>, idx: Int64, n: Int64): Int64 {
        return 1
    }
}

main(args: Array<String>) {
    let t: Tester = if (args.size > loopThreshold) { SubTester() } else { Tester() }
    let empty = Array<Int64>(0, {_ => 0})
    let single = Array<Int64>(1, {_ => inBoundsValue})
    // Issue shape: the loop never reaches the guarded read.
    println("arr: ${t.licmArrayOOB(empty, outOfBoundsIndex, loopTripCount)}")
    // The loop reaches the bounds check, which must still reject the index.
    println("oob: ${t.licmArrayOOB(empty, outOfBoundsIndex, readingLoopTripCount)}")
    // A legal read must still be executed and return a non-zero sum.
    println("in: ${t.licmArrayOOB(single, inBoundsIndex, readingLoopTripCount)}")
}
