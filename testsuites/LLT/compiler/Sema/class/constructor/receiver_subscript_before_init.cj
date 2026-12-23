// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f

class Early {
    let n: Int64
    init() {
        (this)[0]
        this[0]
        n = 1
    }
    operator func [](i: Int64): Int64 { n + i }
}
main() {}

// ASSERT: scan-2 error: '[]' is not allowed to be accessed before all member variables are initialized
// ASSERT: scan receiver_subscript_before_init.cj:12:9:
// ASSERT: scan receiver_subscript_before_init.cj:13:9:
// ASSERT: scan 2 errors generated, 2 errors printed.
