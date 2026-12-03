// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused %diag_json %n.cj 2>&1 | compare %f
// ASSERT: scan-4 "Severity": "error"
// ASSERT: scan-4 "DiagKind": "sema_used_before_initialization"
// ASSERT: scan-4 "Message": "variable 'a' is used before initialization"

public func foo1() {
    var a: Int32
    do {
        if (true) {
            continue
        }
        a = 1
    } while (a == 0)
    println(a)
}

public func foo2() {
    var a: Int32
    do {
        if (true) {
            break
        }
        a = 1
    } while (a == 0)
    println(a)
}

public func foo3() {
    var a: Int32
    do {
        if (true) {
            return
        }
        a = 1
    } while (a == 0)
    println(a)
}

public func foo4() {
    var a: Int32
    do {
        if (true) {
            throw Exception()
        }
        a = 1
    } while (a == 0)
    println(a)
}

main() : Int32 {
    return 0
}

// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
