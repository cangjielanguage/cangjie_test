// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: mylib.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt mylib.cj -o mylib.%middle
// EXEC: %compiler %cmp_opt %f mylib.%middle -o %output
// EXEC: %run %run_opt %output

package client

import mylib.*

interface Local <: Sub {}

extend Int64 <: Local {}

func describe(value: Local): String {
    value.what()
}

main(): Int64 {
    if (describe(1) != "int") { return 1 }
    0
}
