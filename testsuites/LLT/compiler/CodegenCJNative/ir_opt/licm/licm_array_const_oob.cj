// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A locally constructed array lets the slice start fold to a constant. LICM
// must not use the non-null base to speculate this constant-offset element
// load above the bounds check. The unguarded load used to crash at O2/Os/Oz.
// EXEC: %compiler %cmp_opt %enableO2 -Woff unused %f -o %output
// EXEC: %compiler %cmp_opt -Os -Woff unused %f -o %n.os
// EXEC: %compiler %cmp_opt -Oz -Woff unused %f -o %n.oz
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// RUN-EXEC-PIPE: %run %run_opt %n.os %run_args 2>&1 | compare %f
// RUN-EXEC-PIPE: %run %run_opt %n.oz %run_args 2>&1 | compare %f
// ASSERT: scan empty: 0

const outOfBoundsIndex = 100000000000
const loopThreshold = 100

public open class ConstantOffsetTester {
    public open func constantOffsetOOB(size: Int64, n: Int64): Int64 {
        let arr = Array<Int64>(size, {_ => 7})
        var sum = 0
        for (i in 0..n) {
            if (i > loopThreshold && outOfBoundsIndex >= 0 && outOfBoundsIndex < arr.size) {
                sum += arr[outOfBoundsIndex]
            }
        }
        return sum
    }
}

public class ConstantOffsetSubTester <: ConstantOffsetTester {
    public override func constantOffsetOOB(size: Int64, n: Int64): Int64 {
        return 1
    }
}

main(args: Array<String>) {
    let t: ConstantOffsetTester = if (args.size > 200) {
        ConstantOffsetSubTester()
    } else {
        ConstantOffsetTester()
    }
    let size = if (args.size > loopThreshold) { 1 } else { 0 }
    println("empty: ${t.constantOffsetOOB(size, 5)}")
}
