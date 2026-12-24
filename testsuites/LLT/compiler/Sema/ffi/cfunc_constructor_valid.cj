// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

func accept(_: CFunc<(Int64) -> Int64>): Unit {}

main() {
    let p = CPointer<UInt8>()
    let explicit: CFunc<(Int64) -> Int64> = CFunc<(Int64) -> Int64>(p)
    let inferred = CFunc<(Int64) -> Int64>(p)
    let optional: ?CFunc<(Int64) -> Int64> = CFunc<(Int64) -> Int64>(p)
    accept(explicit)
    accept(inferred)
    accept(CFunc<(Int64) -> Int64>(p))
    if (optional.isSome()) { 0 } else { 1 }
}
