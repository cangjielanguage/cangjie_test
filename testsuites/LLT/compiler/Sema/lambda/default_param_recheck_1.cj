// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output

class Box {
    var v: Int64 = 42
}

class A {
    var ptr: Box = Box()

    func get(): Int64 {
        ptr.v
    }
}

class B {
    var raw: Int64 = 0x1337

    func get(): Int64 {
        222
    }
}

func take(f: (A) -> String): Unit {}

func take(f: (B) -> Int64): Unit {
    println(f(B()))
}

main(): Int64 {
    take({ x =>
        func inner(y!: Int64 = x.get()): Int64 {
            y
        }
        inner()
    })
    0
}

/* SCAN
222
*/
