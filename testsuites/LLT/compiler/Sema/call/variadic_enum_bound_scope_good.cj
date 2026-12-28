// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

func collect<T>(_: T, rest: Array<Option<T>>) {
    println(rest.size)
}

class C<T> {
    let v: T

    init(v: T) {
        this.v = v
    }

    func m() {
        collect(v, Option<T>.None, Option<T>.Some(v))
    }
}

main(): Int64 {
    C<Int64>(1).m()
    0
}

/* SCAN
2
*/
