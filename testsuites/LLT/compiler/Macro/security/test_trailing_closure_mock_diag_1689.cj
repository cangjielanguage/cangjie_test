// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %f %cmp_opt %diag_json
// ASSERT: scan sema_mock_not_in_test_mode
// ASSERT: scan mocking features can be used only in the test mode, please pass --test compilation option to compile the package in the test mode
// ASSERT: scan "Errors": 1,

// Guard for issue 1689: in non-test mode, @EnsurePreparedToMock on a trailing
// closure must be recognized by the parser and rejected by the semantic
// checker with sema_mock_not_in_test_mode, exactly like an explicitly passed
// lambda. Before the fix the trailing-closure annotation was ignored and the
// call compiled successfully; after the fix it fails with one error.

func wrap(f: () -> Int64): Int64 {
    return f()
}

main() {
    let x = wrap() @EnsurePreparedToMock { => 42 }
    println(x)
}
