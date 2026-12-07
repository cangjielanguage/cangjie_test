/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-NEG-046: a nested local function whose name or parameter matches a
// contract `variable` is legal: the auxiliary rewrite is confined to the
// generated contract gate blocks, so the nested function body keeps its own
// parameter scope (audit report 2 #13A is fixed).
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args
import stdx.contract.macros.*

@Contract [
    variable x: Int64 = 0
    ensures x == 0
]
func negNestedFuncShadow(): Int64 {
    func g(x: Int64): Int64 { x + 1 }
    return g(5)
}

main() {
    if (negNestedFuncShadow() != 6) {
        throw Exception("nested function parameter was corrupted by the auxiliary rewrite")
    }
    println("ok")
}
