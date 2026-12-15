// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan error: an exception was thrown while evaluating constant
// ASSERT: scan IndexOutOfBoundsException

const A: VArray<VArray<Int64, $2>, $2> = [[1, 2], [3, 4]]
const func id(x: Int64): Int64 { x }
const X = A[id(1)][id(2)]
main() { println(X) }
