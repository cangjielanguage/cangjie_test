// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

func f(_: Array<() -> Int64>): Int64 { 1 }
func f(_: (Int64) -> Int64): Int64 { 2 }

func prefer(_: Array<() -> Int64>): Int64 { 1 }
func prefer(_: () -> Int64): Int64 { 2 }

func sum(base: Int64, fs: Array<() -> Int64>, extra!: Int64): Int64 {
    base + fs[0]() + fs[1]() + extra
}
func sum(_: Int64, _: (Int64) -> Int64, _: (Int64) -> Int64, extra!: Int64): Int64 {
    extra
}

main() {
    if (f({ => 1 }) != 1 || f(({ => 1 })) != 1 || f([{ => 1 }]) != 1) {
        return 1
    }
    if (prefer({ => 1 }) != 2 || prefer(({ => 1 })) != 2) {
        return 2
    }
    if (sum(1, { => 2 }, { => 3 }, extra: 4) != 10) {
        return 3
    }
    return 0
}
