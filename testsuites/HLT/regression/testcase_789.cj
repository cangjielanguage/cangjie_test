/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1501
// Compound assignment on VArray element used to ignore the user-overloaded
// '+' operator (false 'type incompatible in this compound assignment').
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan 11

struct S {
    public var v: Int64
    public init(x: Int64) { v = x }
    public operator func +(other: S): S {
        return S(v + other.v)
    }
}

main(): Int64 {
    var va = VArray<S, $2>(repeat: S(1))
    va[0] += S(10)
    println(va[0].v)
    0
}
