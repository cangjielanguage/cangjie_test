// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %n.%suffix
// EXEC: %run %run_opt %n.%suffix

func f(): Int64 {
    1
}

class InitInTry {
    let a: Int64
    init() {
        try {
            a = f()
        } catch (e: Exception) {
            throw e
        }
    }
    init(x: Int64) {
        a = x
    }
}

class ReadInTry {
    let a: Int64
    init() {
        a = 1
        try {
            println(a)
        } catch (e: Exception) {
        }
    }
    init(x: Int64) {
        a = x
    }
}

main(): Int64 {
    println(InitInTry().a)
    println(InitInTry(5).a)
    println(ReadInTry().a)
    println(ReadInTry(7).a)
    0
}

/* SCAN
1
5
1
1
7
*/
