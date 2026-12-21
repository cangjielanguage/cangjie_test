// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Array literals and subscripts are rejected before BCHIR const evaluation.
// This checks the language boundary; it does not execute ALLOCATE_RAW_ARRAY_EXC.
// EXEC-PIPE-1: %compiler -O0 --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 -g --diagnostic-format=noColor %f -o %output 2>&1 | compare %f
// ASSERT: regex-2 error: expected 'const' expression
// ASSERT: scan expressions of type 'Array' are not constant
// ASSERT: scan-not Internal error
// ASSERT: scan-not Assertion

const func readInTry(index: Int64): Int64 {
    try {
        let values = [10, 20, 30]
        values[index]
    } catch (_: Exception) {
        0
    }
}

const result = readInTry(1)
main() { println(result) }
