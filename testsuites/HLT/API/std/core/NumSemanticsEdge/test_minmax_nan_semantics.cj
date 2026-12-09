/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.unittest.*
import std.unittest.testmacro.*

func nan64(): Float64 {
    return 0.0 / 0.0
}

@Test
class TestMinMaxNanSemantics {
    @TestCase
    func nanSymmetry(): Unit {
        let a = max(1.0, nan64(), [])
        let b = max(nan64(), 1.0, [])
        @Expect(a, b)
    }

    @TestCase
    func currentAsymmetricBehaviorLocked(): Unit {
        @Expect("${max(1.0, nan64(), [])}", "nan")
        @Expect("${max(nan64(), 1.0, [])}", "1.000000")
        @Expect("${min(1.0, nan64(), [])}", "nan")
        @Expect("${max(1.0, 2.0, [nan64()])}", "2.000000")
    }

    @TestCase
    func nanBothArguments(): Unit {
        @Expect("${max(nan64(), nan64(), [])}", "nan")
        @Expect("${min(nan64(), nan64(), [])}", "nan")
    }

    @TestCase
    func integerAggregation(): Unit {
        @Expect(max(1, 2, []), 2)
        @Expect(min(1, 2, []), 1)
        @Expect(max(1, 2, [3, 4, 5]), 5)
        @Expect(min(5, 4, [3, 1, 2]), 1)
        @Expect(max(7, 7, []), 7)
        @Expect(max(-1, -2, []), -1)
        @Expect(min(-1, -2, []), -2)
    }
}
