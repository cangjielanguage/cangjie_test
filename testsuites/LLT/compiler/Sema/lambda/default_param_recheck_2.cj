// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %diag_json %f -o %output

class A {
    let s: String = "hello"

    func get(): Int64 {
        s.size
    }
}

class B {
    var raw: Int64 = 0x1337
}

func take(f: (A) -> Bool): Unit {
    println("A->Bool")
}

func take(f: (B) -> Int64): Unit {
    println(f(B()))
}

main() {
    take({ x =>
        func inner(y!: Int64 = x.get()) {
            y
        }
        inner()
    })
}

// ASSERT: scan-1 sema_not_member_of
// ASSERT: scan "Errors": 1
