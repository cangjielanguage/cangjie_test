/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1498
// Cyclic type alias used to trigger a stack overflow ICE (Error Code 6);
// compiler should report 'type cycle detected' instead.
// EXEC-1: %compiler %cmp_opt %f -o %output 2>&1
// ASSERT: scan type cycle detected

type A = VArray<B, $1>
type B = A

main(): Int64 {
    println("main")
    0
}
