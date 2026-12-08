// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.c runtime_api_test.h
// EXEC: %clang -std=c11 %n.c %cffi_runtime_link -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan runtime api validation pass
// (Linux) ASSERT: scan signal chain: 2
// (Linux) ASSERT: scan signal info: 3
// (Linux) ASSERT: scan signal ignored: 0
// (Linux) ASSERT: scan managed signal masked: 0

main(): Int64 {
    return 0
}
