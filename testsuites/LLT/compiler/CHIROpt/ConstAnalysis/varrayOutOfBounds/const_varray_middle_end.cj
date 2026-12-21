// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler -O0 --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 -g --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// ASSERT: regex (IndexOutOfBoundsException|array index is out of bounds)
// ASSERT: scan-not Internal error
// ASSERT: scan-not Assertion
// ASSERT: scan-not core dumped

const func read(outer: Int64, middle: Int64): Int64 {
    let values: VArray<VArray<VArray<Int64, $2>, $2>, $2> = [
        [[1, 2], [3, 4]], [[5, 6], [7, 8]]
    ]
    values[outer][middle][0]
}

const result = read(0, 2)
main() { println(result) }
