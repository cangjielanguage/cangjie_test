// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC-PIPE-0: %run %run_opt %output | compare %f
// ASSERT: scan-1 42

func pass<T>(value: T): T { value }

main() {
    let callback: CFunc<(Int64) -> Int64> = { x: Int64 => x + 1 }
    let f = pass<CFunc<(Int64) -> Int64>>(callback)
    unsafe { println(f(41)) }
}
