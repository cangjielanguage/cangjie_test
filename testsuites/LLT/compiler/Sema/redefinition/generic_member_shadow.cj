// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

class Wrapper<T> {
    func pick<T>(value: T): T { value }
    func read(T: Int64): Int64 { T }
}

enum Choice<T> {
    Pick | Pick(T)
}

main(): Int64 {
    let w = Wrapper<String>()
    let _: Choice<Int64> = Choice<Int64>.Pick
    let _: Choice<Int64> = Choice<Int64>.Pick(42)
    w.pick<Int64>(w.read(42)) - 42
}
