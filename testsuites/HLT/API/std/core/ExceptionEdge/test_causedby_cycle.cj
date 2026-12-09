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
class TestCausedByCycle {
    @TestCase
    func causedBySetGetReset(): Unit {
        let a = Exception("outer")
        let b = Exception("inner")
        a.causedBy = b
        @Expect(a.causedBy.isSome(), true)
        @Expect(a.causedBy.getOrThrow().toString(), "Exception: inner")
        a.causedBy = None<Exception>
        @Expect(a.causedBy.isNone(), true)
        let c2 = Exception("second")
        a.causedBy = c2
        @Expect(a.causedBy.getOrThrow().toString(), "Exception: second")
    }

    @TestCase
    func selfCycleAllowedAndToStringFinite(): Unit {
        let selfE = Exception("self")
        selfE.causedBy = selfE
        @Expect(selfE.causedBy.isSome(), true)
        @Expect(selfE.toString(), "Exception: self")
    }

    @TestCase
    func twoNodeCycleToStringFinite(): Unit {
        let x = Exception("x")
        let y = Exception("y")
        x.causedBy = y
        y.causedBy = x
        @Expect(x.toString(), "Exception: x")
        @Expect(y.toString(), "Exception: y")
    }

    @TestCase
    func threeLevelChainTraversable(): Unit {
        let l1 = Exception("l1")
        let l2 = Exception("l2")
        let l3 = Exception("l3")
        l1.causedBy = l2
        l2.causedBy = l3
        @Expect(l1.causedBy.getOrThrow().causedBy.getOrThrow().toString(), "Exception: l3")
    }

    @TestCase
    func toStringExcludesCausedBy(): Unit {
        let wrap = Exception("wrap-msg")
        wrap.causedBy = Exception("root-cause")
        @Expect(wrap.toString(), "Exception: wrap-msg")
    }
}
