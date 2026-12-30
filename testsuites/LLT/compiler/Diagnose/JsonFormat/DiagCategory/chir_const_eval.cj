// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE-1: %compiler --diagnostic-format=json %f 2>&1 | compare %f

const func divide(d: Int64): Int64 {
    return 1 / d
}

const X = divide(0)

main() {
    println(X)
}

// ASSERT: scan "DiagKind": "const_eval_exception"
// ASSERT: scan "DiagCategory": "chir"
