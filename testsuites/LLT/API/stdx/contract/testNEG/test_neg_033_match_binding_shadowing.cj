/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-NEG-033: a `match` case binding may share its name with a function-level
// auxiliary variable. The auxiliary rewrite is confined to the generated
// contract gate blocks, so the pattern is not corrupted (audit 16.18, match
// variant, is fixed).
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args

import stdx.contract.macros.*

@Contract
class Neg033MatchBindingShadow {
    @Contract[variable idx: Int64 = 0]
    public func m(x: Int64): Int64 {
        match (x) {
            case idx => return 1
            case _ => return 0
        }
    }
}

main() {
    let host = Neg033MatchBindingShadow()
    if (host.m(2) != 1 || host.m(0) != 1) {
        throw Exception("match binding was corrupted by the auxiliary rewrite")
    }
    println("ok")
}
