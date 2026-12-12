// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

let g1 = read(C())
let g2: Int64 = source()

func source(): Int64 {
    42
}

interface I {
    func get(): Int64
}

interface J {
    func get(): Int64 {
        g2
    }
}

abstract class B <: I & J {}

class C <: B {
    public func get(): Int64 {
        1
    }
}

func read(x: I): Int64 {
    x.get()
}

main() {
    println(g1)
}

/* SCAN
1
*/
