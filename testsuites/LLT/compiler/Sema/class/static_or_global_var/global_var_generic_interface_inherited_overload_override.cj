// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A nearer override for one generic interface instance must not hide the inherited implementation for another.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 | compare %f

let early = read(C())
let late = 42

interface I<T> {
    func f(x: T): Int64
}

open class A {
    public open func f(x: Int64): Int64 {
        1
    }
    public open func f(x: String): Int64 {
        late
    }
}

open class B <: A {
    public override func f(x: Int64): Int64 {
        2
    }
}

class C <: B & I<Int64> & I<String> {}

func read(x: I<String>): Int64 {
    x.f("")
}

main() {}

// ASSERT: scan-1 error: global/static variable 'late' is used before initialization during initializing 'early'
// ASSERT: scan-1 1 error generated
