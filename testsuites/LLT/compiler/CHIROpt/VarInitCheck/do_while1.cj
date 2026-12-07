// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused %diag_json %n.cj 2>&1 | compare %f
// ASSERT: scan-2 "Severity": "error"
// ASSERT: scan-2 "DiagKind": "sema_used_before_initialization"
// ASSERT: scan-1 "Message": "variable 'b' is used before initialization"
// ASSERT: scan-1 "Message": "variable 'a' is used before initialization"

public func foo1() {
    var a: Int32
    var b: Int32
    do {
        a = 1
    } while (a == 0 && b == 0)
    println(a)
}

public func foo2() {
    do {
        var a: Int32
        println(a)
    } while (false)
}

main() : Int32 {
    return 0
}

// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
