// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

let g1 = C().safe()
let g2: Int64 = source()

func source(): Int64 {
    42
}

open class A {
    public open func get(): Int64 {
        1
    }
}

class C <: A {
    public override func get(): Int64 {
        g2
    }
    public func safe(): Int64 {
        super.get()
    }
}

main() {
    println(g1)
}

/* SCAN
1
*/
