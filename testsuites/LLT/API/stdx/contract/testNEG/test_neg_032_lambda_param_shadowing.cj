/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-NEG-032: a lambda parameter may share its name with a function-level
// auxiliary variable. The auxiliary rewrite is confined to the generated
// contract gate blocks, so the lambda parameter is no longer corrupted into
// `contractGhostGet(...)` (audit 16.18 is fixed).
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract
class Neg032LambdaParamShadow {
    @Contract[
        variable total: Int64 = 0
        ensures total == 3
    ]
    public func f(): Int64 {
        let g = { total: Int64 => total * 2 }
        @ghost ( total = 3 )
        return g(2)
    }
}

main() {
    let host = Neg032LambdaParamShadow()
    if (host.f() != 4) {
        throw Exception("lambda parameter was corrupted by the auxiliary rewrite")
    }
    println("ok")
}
