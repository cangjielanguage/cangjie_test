// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

func collect<T>(_: T, rest: Array<Option<T>>) {
    println(rest.size)
}

func forward<T>(value: T) {
    collect(value, (Option<T>.None), Option<T>.Some(value))
}

enum Example<T> {
    Empty | Value(T)

    static func check(value: T) {
        collect(value, Option<T>.None, Option<T>.Some(value))
    }
}

main() {
    forward(1)
    Example<Int64>.check(1)
}

/* SCAN
2
2
*/
