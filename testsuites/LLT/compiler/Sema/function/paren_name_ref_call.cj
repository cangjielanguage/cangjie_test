// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

func f(x: Int64): Int64 {
    return x + 1
}

class C {
    static func s(): Int64 {
        return 2
    }
}

enum E {
    | A
    | B(Int64)
}

main(): Int64 {
    let a = (f)(1)
    let b = ((C)).s()
    let _ = (E).B(1)
    if (a + b != 4) {
        return 1
    }
    return 0
}
