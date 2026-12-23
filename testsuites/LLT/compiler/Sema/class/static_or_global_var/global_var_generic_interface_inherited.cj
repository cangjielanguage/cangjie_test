// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

let early = read(A())
let late: String = source()

func source(): String {
    "late"
}

interface I<T> {
    prop value: T
}

class A <: I<Int64> {
    public prop value: Int64 {
        get() {
            1
        }
    }
}

open class Base {
    public prop value: String {
        get() {
            late
        }
    }
}

class B <: Base & I<String> {}

func read(x: I<Int64>): Int64 {
    x.value
}

main() {
    println(early)
}

/* SCAN
1
*/
