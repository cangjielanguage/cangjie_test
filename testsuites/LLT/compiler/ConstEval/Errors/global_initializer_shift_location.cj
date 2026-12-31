// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %n.cj 2>&1 | compare %f
// ASSERT: scan const Z = 1 << neg()
// ASSERT: scan note: ArithmeticException: Overshift

const func neg(): Int64 { -1 }
const Z = 1 << neg()
main() { println(Z) }
