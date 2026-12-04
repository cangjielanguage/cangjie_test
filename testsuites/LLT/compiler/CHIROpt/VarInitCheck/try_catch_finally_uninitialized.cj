// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused %diag_json %n.cj 2>&1 | compare %f
// ASSERT: scan-5 "Severity": "error"
// ASSERT: scan-5 "DiagKind": "chir_used_before_initialization"
// ASSERT: scan-3 "Message": "variable 'a' is used before initialization"
// ASSERT: scan-2 "Message": "variable 'b' is used before initialization"

class CA {
    var x = 1
}

public func tryCatchFinallyUninitialized() {
    let a: CA
    let b: CA
    try {
        a = CA()
    } catch (_) {
        println(a.x)
        b = CA()
    } finally {
        println("${a.x}, ${b.x}")
    }
    println("${a.x}, ${b.x}")
}

main(): Int32 {
    return 0
}
