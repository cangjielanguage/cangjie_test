// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler -O0 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 -g %f -o %output 2>&1 | compare %f

const func oob1(i: Int64): Int64 {
    let a: VArray<Int64, $2> = [10, 20]
    return a[i]
}

const Y = oob1(2)

main() {
    println(Y)
}

// ASSERT: regex (IndexOutOfBoundsException|array index is out of bounds)
// ASSERT: scan-not Internal error
// ASSERT: scan-not core dumped
