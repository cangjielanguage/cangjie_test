// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %frontendCompiler %typecheck %noColor %f 2>&1 | compare %f
// ASSERT: scan-1 class 'Sub' missing abstract modifier
// ASSERT: scan-1 unimplemented interface property 'p'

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

class Sub<T> <: Base<T> & J {
    public init(x: T) {
        super(x)
    }
}

main() {
    let s: J = Sub<Int64>(123)
    println(s.p)
}
