// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

func f<T>(): Unit {
    let v = CFunc<(Int64) -> Int64>.foo
}

main(): Int64 { 0 }

// ASSERT: scan-1 error: undeclared identifier 'foo'
// ASSERT: scan-1 1 error generated, 1 error printed.
// ASSERT: scan-not Internal Compiler Error
