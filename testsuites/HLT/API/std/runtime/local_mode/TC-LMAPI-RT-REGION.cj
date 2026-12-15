/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode -o %output %f --mock=off %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.runtime.*
import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

@Test
class Test_TC_LMAPI_RT_REGION {
    // the local allocation counter is monotonic across local constructions
    @TestCase
    func allocationCounterTracksLocals(): Unit {
        let s0 = getAllocatedLocalObjectSize()
        let big: Array<UInt8> @local! =
            Array<UInt8>(1024 * 1024, repeat: 1) @local!
        let s1 = getAllocatedLocalObjectSize()
        @Expect(s1 >= s0, true)
        @Expect(big.size, 1048576)
        let small: Array<Int64> @local! = Array<Int64>(3, repeat: 7) @local!
        let s2 = getAllocatedLocalObjectSize()
        @Expect(s2 >= s1, true)
        @Expect(small[1], 7)
    }
}
