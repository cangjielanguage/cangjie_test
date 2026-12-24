// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: %n.pkg.cj
// EXEC: %compiler %cmp_opt %n.pkg.cj %compile_lib_opt -o libqualifiedfunc.%lib_extension
// EXEC: %compiler %cmp_opt -O0 %f libqualifiedfunc.%lib_extension -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %f libqualifiedfunc.%lib_extension -o %output
// RUN-EXEC: %run %output

import qualifiedfunc
main(): Int64 {
    let integer = qualifiedfunc.identity<Int64>
    let text = qualifiedfunc.identity<String>
    let pair = qualifiedfunc.second<Int64, String>
    let ordinary = qualifiedfunc.ordinary
    if (integer(3) != 3 || text("ok") != "ok" || pair(1, "second") != "second" ||
        ordinary(4) != 5) { return 1 }
    return 0
}
