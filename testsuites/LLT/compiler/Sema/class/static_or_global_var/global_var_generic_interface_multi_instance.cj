// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Different generic interface instances must only match members with the corresponding instantiated signature.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

let early = readC(C())
let earlyReversed = readD(D())
let late = 42

interface I<T> {
    func f(x: T): Int64
}

class C <: I<Int64> & I<String> {
    public func f(x: Int64): Int64 {
        late
    }
    public func f(x: String): Int64 {
        1
    }
}

class D <: I<String> & I<Int64> {
    public func f(x: Int64): Int64 {
        late
    }
    public func f(x: String): Int64 {
        1
    }
}

func readC(x: I<String>): Int64 {
    x.f("")
}

func readD(x: I<String>): Int64 {
    x.f("")
}

main() {
    println(early)
    println(earlyReversed)
}

/* SCAN
1
1
*/
