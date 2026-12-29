// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan sat-prop

interface I {
    func magic(): String
}

open class Base<T> {
    public var x: T

    public init(x: T) {
        this.x = x
    }
}

extend<U> Base<U> where U <: I {
    public prop p: String {
        get() {
            this.x.magic()
        }
    }
}

interface J {
    prop p: String
}

class Impl <: I {
    public func magic(): String {
        "ok"
    }
}

class Sub<T> <: Base<T> & J where T <: I {
    public init(x: T) {
        super(x)
    }
}

main() {
    let s: J = Sub<Impl>(Impl())
    println("sat-prop ${s.p}")
}
