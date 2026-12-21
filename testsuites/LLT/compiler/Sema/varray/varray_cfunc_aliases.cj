// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

import std.core
import std.core as renamedCore
import std.core.CFunc as Callback

type IntCallback = core.CFunc<(Int32) -> Int32>

main(): Int64 {
    let direct: core.CFunc<(Int32) -> Int32> = { value => value + 1 }
    let pointer = CPointer<Unit>(direct)
    let fromCore: core.CFunc<(Int32) -> Int32> = core.CFunc<(Int32) -> Int32>(pointer)
    let fromPackage: renamedCore.CFunc<(Int32) -> Int32> = renamedCore.CFunc<(Int32) -> Int32>(pointer)
    let fromImport: Callback<(Int32) -> Int32> = Callback<(Int32) -> Int32>(pointer)
    let fromTypeAlias: IntCallback = fromImport
    unsafe {
        if (fromCore(1) != 2 || fromPackage(2) != 3 || fromImport(3) != 4 || fromTypeAlias(4) != 5) {
            return 1
        }
    }
    0
}
