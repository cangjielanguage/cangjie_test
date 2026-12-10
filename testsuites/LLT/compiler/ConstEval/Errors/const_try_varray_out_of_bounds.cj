// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler -O0 %noColor %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 -g %noColor %f -o %output 2>&1 | compare %f
// ASSERT: scan IndexOutOfBoundsException
// ASSERT: scan-not Internal error
// ASSERT: scan-not Assertion

// Like tryDivZero_Int64.cj, constant evaluation currently diagnoses a built-in
// exception without executing catch. The runtime counterpart returns 99.
const func read(i: Int64): Int64 {
    try {
        let values: VArray<Int64, $3> = [11, 12, 13]
        values[i]
    } catch (_: Exception) {
        99
    }
}
const result = read(3)
main() { println(result) }
