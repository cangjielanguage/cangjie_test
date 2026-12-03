// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

@~local func identity(x: Int64): Int64 { x }
@~local func inferred() { 1 }
@~local func generic<T>(x: T): T { x }

let globalFunction: (Int64) -> Int64 = identity

main(): Int64 {
    let plain: (Int64) -> Int64 = identity
    let result: Int64 = generic(plain(globalFunction(inferred())))
    if (result == 1) { 0 } else { 1 }
}
