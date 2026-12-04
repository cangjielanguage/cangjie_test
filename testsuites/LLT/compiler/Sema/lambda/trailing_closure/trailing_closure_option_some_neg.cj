// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %frontendCompiler %diag_json %f 2>&1 | compare %f

main(): Int64 {
    let x = Some<Any> { => 1 }
    return 0
}

// ASSERT: scan-1 "DiagKind": "sema_trailing_lambda_cannot_used_for_non_function",
