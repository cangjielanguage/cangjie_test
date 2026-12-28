// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %diag_json %f -o %output 2>&1 | compare %f

type A = (B)
type B = A
type C = ((D))
type D = (VArray<(C), $1>)

main() {}

// ASSERT: scan-4 sema_typealias_cycle
// ASSERT: scan "Errors": 4,
