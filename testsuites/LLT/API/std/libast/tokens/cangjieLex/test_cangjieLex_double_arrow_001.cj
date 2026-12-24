/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// EXEC: %compiler %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %run %run_opt %n.%suffix %run_utest_opt %run_args

import std.ast.*

@Test
class Test_cangjieLex_double_arrow {
    @TestCase
    func test_adjacent_double_arrow(): Unit {
        let tks = cangjieLex(">=> >=>")
        @Expect(tks.size, 4)
        @Expect(tks[0].kind.toString(), "GT")
        @Expect(tks[0].value, ">")
        @Expect(tks[1].kind.toString(), "DOUBLE_ARROW")
        @Expect(tks[1].value, "=>")
        @Expect(tks[2].kind.toString(), "GT")
        @Expect(tks[2].value, ">")
        @Expect(tks[3].kind.toString(), "DOUBLE_ARROW")
        @Expect(tks[3].value, "=>")
    }

    @TestCase
    func test_single_double_arrow(): Unit {
        let tks = cangjieLex(">=>")
        @Expect(tks.size, 2)
        @Expect(tks[0].kind.toString(), "GT")
        @Expect(tks[1].kind.toString(), "DOUBLE_ARROW")
    }
}
