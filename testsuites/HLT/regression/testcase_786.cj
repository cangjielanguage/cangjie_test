/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1498
// Out-of-bounds access in const VArray evaluation used to trigger ICE 12
// (unstable, sometimes leaked to runtime); compiler should report the
// constant evaluation failure instead.
// EXEC-1: %compiler %cmp_opt %f -o %output 2>&1
// ASSERT: scan an exception was thrown while evaluating constant

const A: VArray<Int64, $3> = [1, 2, 3]
const func id(x: Int64): Int64 { return x }
const X: Int64 = A[id(3)]

main(): Int64 { println(X); 0 }
