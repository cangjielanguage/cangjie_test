// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %compile_lib_opt %f -o %output

let viaThis = C().callThis()
let viaSuper = C().callSuper()
let g2: Int64 = source()

func source(): Int64 {
    42
}

open class A {
    public open func get(): Int64 {
        g2
    }
}

class C <: A {
    public override func get(): Int64 {
        1
    }
    public func callThis(): Int64 {
        this.get()
    }
    public func callSuper(): Int64 {
        super.get()
    }
}

main() {
    println(viaThis);
    println(viaSuper)
}

// ASSERT: scan-1 error: global/static variable 'g2' is used before initialization during initializing 'viaSuper'
// ASSERT: scan-1 1 error generated
