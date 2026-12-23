// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

import std.core

let f: core.CFunc<(Int64) -> Unit> = { _ => () }

main(): Int64 {
    let a: core.CFunc<(CPointer<Int8>) -> Unit> = { _ => () }
    let b: CFunc<(CPointer<Int8>) -> Unit> = a
    unsafe {
        b(CPointer<Int8>())
        f(0)
    }
    return 0
}
