// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

func foo<R>(b!: Int64 = { R: Int64 => R + 1 }(1)) {
    return b
}

interface Source {
    static func get(): Int64
}

class Item <: Source {
    public static func get(): Int64 { 42 }
}

func mixed<R>(b!: Int64 = { R: Int64 => { x: Int64 => x + R }(1) }(2) + R.get()): Int64 where R <: Source {
    b
}

func identity<T>(x: T, f!: (T) -> T = { T: T => T }): T {
    f(x)
}

main(): Int64 {
    if (foo<Int64>() != 2 || foo<String>() != 2) {
        return 1
    }
    if (mixed<Item>() != 45) {
        return 2
    }
    if (identity<Int64>(3) != 3) {
        return 3
    }
    0
}
