// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %f %cmp_opt %diag_json
// ASSERT: scan expected declaration, found lambda expression
// ASSERT: scan "Errors": 1,

// Companion guard for issue 1689: an annotation other than
// @OverflowWrapping/@EnsurePreparedToMock on a trailing closure must be
// rejected exactly like on an explicitly passed lambda, instead of being
// silently ignored. Before the fix this file compiled without diagnostics.

func wrap(f: () -> Int64): Int64 {
    return f()
}

main() {
    let x = wrap() @Deprecated { => 42 }
    println(x)
}
