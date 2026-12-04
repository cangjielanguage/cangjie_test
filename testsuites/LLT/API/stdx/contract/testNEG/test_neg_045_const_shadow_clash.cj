/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-NEG-045: a `const` local may share its name with a function-level
// contract `variable`. The auxiliary rewrite is confined to the generated
// contract gate blocks, so the body reads the constant and the two scopes stay
// disjoint (audit report 2 #13B is fixed).
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args
import stdx.contract.macros.*

@Contract [
    variable x: Int64 = 0
    ensures x == 0
]
func negConstShadow(): Int64 {
    const x = 5
    return x
}

main() {
    if (negConstShadow() != 5) {
        throw Exception("body read the auxiliary variable instead of the local constant")
    }
    println("ok")
}
