// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Calling the safe inherited overload through its matching generic interface instance must compile and run.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

let early = read(C())
let late = 42

interface I<T> {
    func f(x: T): Int64
}

open class A {
    public func f(x: Int64): Int64 {
        1
    }
    public func f(x: String): Int64 {
        late
    }
}

class C <: A & I<Int64> & I<String> {}

func read(x: I<Int64>): Int64 {
    x.f(0)
}

main() {
    println(early)
}

/* SCAN
1
*/
