/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-NEG-047: a `catch` binding may share its name with a function-level
// contract `variable`. The auxiliary rewrite is confined to the generated
// contract gate blocks, so the handler still sees the exception binding (audit
// report 2 #14 is fixed).
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args
import stdx.contract.macros.*

@Contract [
    variable ex: Exception = Exception("aux")
    ensures r: true
]
func negCatchShadow(): Int64 {
    try {
        throw Exception("boom")
    } catch (ex: Exception) {
        println(ex.message)
    }
    return 0
}

main() {
    if (negCatchShadow() != 0) {
        throw Exception("catch binding was corrupted by the auxiliary rewrite")
    }
    println("ok")
}
