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

@Test
class TestOptionEdge {
    @TestCase
    func someSemantics(): Unit {
        let o: Option<Int64> = Some(7)
        @Expect(o.isSome(), true)
        @Expect(o.isNone(), false)
        @Expect(o.getOrThrow(), 7)
    }

    @TestCase
    func noneSemantics(): Unit {
        let n: Option<Int64> = None
        @Expect(n.isNone(), true)
        @Expect(n.isSome(), false)
    }

    @TestCase
    func getOrThrowNoneThrows(): Unit {
        let n: Option<Int64> = None
        @AssertThrows[NoneValueException](n.getOrThrow())
    }

    @TestCase
    func equalityAndInterpolation(): Unit {
        let a: Option<Int64> = Some(7)
        let b: Option<Int64> = Some(7)
        let n: Option<Int64> = None
        @Expect(a == b, true)
        @Expect(a != n, true)
        @Expect(n.isNone(), true)
        @Expect("${a}", "Some(7)")
        @Expect("${n}", "None")
    }

    @TestCase
    func ifSomeIfNoneHelpers(): Unit {
        let hitSome = Box(false)
        let hitNone = Box(false)
        ifSome(Some<Int64>(1), { v => hitSome.value = v == 1 })
        let noneVal: Option<Int64> = None
        ifNone(noneVal, { => hitNone.value = true })
        @Expect(hitSome.value, true)
        @Expect(hitNone.value, true)
    }
}
