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

// concat loops on String @local! do not trigger GC: the std library provides
// operator func +(this @local!, right: String), the result stays in the same
// local region, and the loop itself allocates no heap object.
// note: only the @local! receiver provides the + overload, so the exclusive
// receiver is used.
exclave func buildLocalString(): String @local! {
    var s: String @local! = ""
    for (i in 0..1000) {
        s = s + "x"
    }
    s
}

@Test
class Test_h02_string_concat_loop {
    // h02: a 1000-iteration concat loop on String @local! allocates no heap
    // object, so the GC count moves by at most one and the size is exact
    @TestCase
    func concatLoopGcTolerance(): Unit {
        GC(heavy: true)
        let before = getGCCount()
        let s: String @local! = buildLocalString()
        let after = getGCCount()
        @Expect(after - before <= 1, true)
        @Expect(s.size == 1000, true)
    }
}
