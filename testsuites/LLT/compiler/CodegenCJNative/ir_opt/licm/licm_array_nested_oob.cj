// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A nested access also loads the inner array size through a constant GEP after
// the dynamic outer GEP. LICM must not speculate that size load above the guard.
// EXEC: %compiler %cmp_opt %enableO2 -Woff unused %f -o %output
// EXEC: %compiler %cmp_opt -Os -Woff unused %f -o %n.os
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// RUN-EXEC-PIPE: %run %run_opt %n.os %run_args 2>&1 | compare %f
// ASSERT: scan guarded: 0
// ASSERT: scan valid: 99799101

const outOfBoundsIndex = 1000000000000
const loopThreshold = 100
const validArraySize = 1000

public open class NestedOffsetTester {
    public open func nestedDynamicOOB(
        arr: Array<Array<Int64>>,
        outer: Int64,
        inner: Int64,
        valid: Bool
    ): Int64 {
        var sum = 0
        for (i in 0..100000) {
            if (i > loopThreshold && valid) {
                sum += arr[outer][inner]
            }
        }
        return sum
    }
}

public class NestedOffsetSubTester <: NestedOffsetTester {
    public override func nestedDynamicOOB(
        arr: Array<Array<Int64>>,
        outer: Int64,
        inner: Int64,
        valid: Bool
    ): Int64 {
        return 1
    }
}

main(args: Array<String>) {
    let t: NestedOffsetTester = if (args.size > loopThreshold) {
        NestedOffsetSubTester()
    } else {
        NestedOffsetTester()
    }
    let empty = Array<Array<Int64>>(0, { _ => Array<Int64>(0, { _ => 0 }) })
    println("guarded: ${t.nestedDynamicOOB(empty, outOfBoundsIndex, outOfBoundsIndex, false)}")
    let inner = Array<Int64>(validArraySize, { i => i })
    let outer = Array<Array<Int64>>(validArraySize, repeat: inner)
    println("valid: ${t.nestedDynamicOOB(outer, validArraySize - 1, validArraySize - 1, true)}")
}
