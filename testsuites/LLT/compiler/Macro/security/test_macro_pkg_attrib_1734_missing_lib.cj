// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: test_macro_pkg_attrib_1734_ab.lib.cj test_macro_pkg_attrib_1734_a_b.lib.cj
// EXEC: %compiler -Woff unused %cmp_macro test_macro_pkg_attrib_1734_ab.lib.cj
// EXEC: %compiler -Woff unused %cmp_macro test_macro_pkg_attrib_1734_a_b.lib.cj
// EXEC: %rmfile lib-macro_a.b.%dylib_suffix
// EXEC-1: %run_macro %compiler %cmp_opt --debug-macro %f > %n.log 2>&1
// EXEC: %cat %n.log | %grep "Cannot find method from dynamic libs for macro call 'M'"
// EXEC-1: %cat %n.log | %grep "macro call 'Mb'"

// #1734: after removing lib-macro_a.b, only package a_b's dynamic library is
// loaded; package a.b keeps its cjo but has no dynamic library. @Mb expands
// successfully from a_b and only @M fails with the cannot-find diagnostic.
import a.b.M
import a_b.M as Mb

main(): Int64 {
    @Mb(1)
    @M(2)
    return 0
}
