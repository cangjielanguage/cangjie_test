// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %diag_json %n.cj 2>&1 | compare %f
// ASSERT: scan "DiagKind": "sema_global_var_used_before_initialization"
// ASSERT: scan global/static variable 'b' is used before initialization during initializing 'b'


class CA {
    static mut prop a : Int64 {
        get() { println(b); b }
        set(d)  { }
    }
    static var b: Int64
    static init() {
        b = a
        b = 5
    }
}

main() {
    0
}
