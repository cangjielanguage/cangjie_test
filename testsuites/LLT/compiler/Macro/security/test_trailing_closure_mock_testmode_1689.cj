// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// EXEC: %run %run_opt %output %run_utest_opt %run_args

// Companion guard for issue 1689: in the test mode a trailing closure
// carrying @EnsurePreparedToMock must be accepted and evaluated normally,
// matching an explicitly passed lambda. The non-test mode rejection is
// covered by test_trailing_closure_mock_diag_1689.cj.

import std.unittest.*
import std.unittest.testmacro.*

func wrap(f: () -> Int64): Int64 {
    return f()
}

@Test
class TrailingClosureMockTestModeTest {
    @TestCase
    func trailingClosureMockAcceptedInTestMode(): Unit {
        let x = wrap() @EnsurePreparedToMock { => 42 }
        @Expect(x, 42)
    }
}
