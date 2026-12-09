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

class FlagHolder {
    var called = false
}

@Test
class TestOptionCorpusSemantics {
    @TestCase
    func toStringTransparency(): Unit {
        @Expect(Some(7).toString(), "Some(7)")
        @Expect(Some(1.5).toString(), "Some(1.500000)")
        @Expect((None<Int64>).toString(), "None")
    }

    @TestCase
    func noneSemantics(): Unit {
        let na = None<Int64>
        let nb = None<Int64>
        @Expect(na == nb, true)
        @Expect(na.hashCode(), 0)
        @Expect((None<Int64>) != Some(0), true)
    }

    @TestCase
    func nestedMatrix(): Unit {
        let c1: Option<Option<Int64>> = Some(Some(5))
        @Expect(c1.isSome(), true)
        @Expect(c1.getOrThrow().getOrThrow(), 5)
        let c2: Option<Option<Int64>> = Some(None)
        @Expect(c2.isSome(), true)
        @Expect(c2.getOrThrow().isNone(), true)
        @Expect(c2.getOrThrow() == None<Int64>, true)
        @Expect(Some(1).isSome(), true)
        @Expect((None<Int64>).isNone(), true)
    }

    @TestCase
    func getOrDefaultLaziness(): Unit {
        let some: Option<Int64> = Some(7)
        let none: Option<Int64> = None<Int64>
        @Expect(some.getOrDefault({ => 99 }), 7)
        @Expect(none.getOrDefault({ => 99 }), 99)
        let flag = FlagHolder()
        let r1 = Some(7).getOrDefault({ => flag.called = true; 99 })
        @Expect(r1 == 7 && !flag.called, true)
        let r2 = None<Int64>.getOrDefault({ => flag.called = true; 99 })
        @Expect(r2 == 99 && flag.called, true)
        let s: Option<String> = None<String>
        @Expect(s.getOrDefault({ => "fb" }), "fb")
    }

    @TestCase
    func arrayPropagation(): Unit {
        let f1 = [Some(1), None<Int64>, Some(2)]
        let f2 = [Some(1), None<Int64>, Some(2)]
        let f3 = [Some(1), None<Int64>, Some(3)]
        @Expect(f1 == f2, true)
        @Expect(f1[1].isNone(), true)
        @Expect(f1[2].getOrThrow(), 2)
        @Expect(f1 != f3, true)
    }
}
