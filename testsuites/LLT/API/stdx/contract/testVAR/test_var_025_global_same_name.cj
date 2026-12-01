/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-VAR-025 (S-01): a function-level auxiliary variable that shares its name
// with a global variable must not hijack the ordinary function body. The
// auxiliary rewrite is confined to the generated contract gate blocks, so
// `return g` reads the global (42), not the auxiliary slot (1).
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args
import stdx.contract.macros.*

public var g: Int64 = 42

@Contract [
    variable g: Int64 = 1
    ensures g == 1
]
func readGlobal(): Int64 {
    return g
}

main() {
    let r = readGlobal()
    if (r != 42) {
        throw Exception("function body read the contract variable instead of the global")
    }
    println("readGlobal=${r} global=${g}")
}
