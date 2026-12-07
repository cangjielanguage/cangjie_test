// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused %diag_json %n.cj 2>&1 | compare %f
// ASSERT: scan "DiagKind": "sema_used_before_initialization"

class CA {
    var x = 1
}

func foo() {
    var ca: CA
    try {
        println(ca.x)
        ca = CA()
        println(ca.x)
    } catch (_: Exception) {
        println(ca.x)
    } finally {
        println(ca.x)
    }
    ()
}

main() {
    foo();
    0
}
