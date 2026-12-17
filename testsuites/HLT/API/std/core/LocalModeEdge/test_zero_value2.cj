/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %local %cmp_opt --experimental --enable-local-mode %f -o %output --mock=off %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.unittest.*
import std.unittest.testmacro.*

struct S2 {
    var a: Int64 = 0
    var b: Int64 = 0
}

@Test
class TestZeroValue2 {
    @TestCase
    func overwritePattern(): Unit {
        var v: Int64 @local! = unsafe { zeroValue2<Int64>() }
        v = 42
        @Expect(v, 42)
    }

    @TestCase
    func zeroBytes(): Unit {
        let raw: Int64 @local! = unsafe { zeroValue2<Int64>() }
        @Expect(raw, 0)
    }

    @TestCase
    func arrayPlaceholder(): Unit {
        let arr: Array<Int64> @local! = Array<Int64>(4, repeat: unsafe { zeroValue2<Int64>() })
        arr[0] = 1
        arr[3] = 4
        @Expect(arr[0] == 1 && arr[1] == 0 && arr[2] == 0 && arr[3] == 4, true)
    }

    @TestCase
    func structPlaceholder(): Unit {
        var s: S2 @local! = unsafe { zeroValue2<S2>() }
        s.a = 5
        @Expect(s.a == 5 && s.b == 0, true)
    }
}
