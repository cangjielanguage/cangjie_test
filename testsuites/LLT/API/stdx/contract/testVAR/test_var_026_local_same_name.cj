/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-VAR-026 (S-05): a local variable declared in the function body may share
// its name with a function-level contract variable. The contract expression
// scope does not include body locals, so the two scopes are disjoint: the body
// returns the local (5) and `ensures` observes the auxiliary slot (1).
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args
import stdx.contract.macros.*

@Contract [
    variable n: Int64 = 1
    ensures n == 1
]
func shadowLocal(): Int64 {
    var n = 5
    return n
}

main() {
    let r = shadowLocal()
    if (r != 5) {
        throw Exception("local variable was hijacked by the contract variable")
    }
    println("shadowLocal=${r}")
}
