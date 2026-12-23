// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: test_macro_pkg_attrib_1734_ab.lib.cj test_macro_pkg_attrib_1734_a_b.lib.cj %n.expect.out
// EXEC: %compiler -Woff unused %cmp_macro test_macro_pkg_attrib_1734_ab.lib.cj
// EXEC: %compiler -Woff unused %cmp_macro test_macro_pkg_attrib_1734_a_b.lib.cj
// EXEC: %run_macro %compiler %cmp_opt --debug-macro %f -o %output
// EXEC: %run %run_opt %output > %n.%realOut 2>&1
// EXEC: %diff %n.expect.out %n.%realOut

// Guard for issue 1734: macro libraries must resolve to the declaring
// package's own library file, never by bare symbol name across loaded
// libraries. Packages `a.b` and `a_b` produce the same macro symbol
// (macroCall_c_M_a_b) because GetMacroFuncName maps '.' and ':' to '_'. Both
// libraries are built into the flat layout (<dir>/lib-macro_<pkg>.so next to
// <dir>/<pkg>.cjo) and both macros are expanded in one program: each expansion
// must execute its own package's implementation. This is a flat-layout
// functional smoke test; the regression guard is the negative LLT
// test_macro_pkg_attrib_1734_missing_lib.cj plus the compiler unit tests
// MacroEmptyLibPathTest (EmptyLibPathDoesNotScanOpenedLibHandles,
// TrustedMacroLibRejectsCollidingPackage,
// TrustedMacroLibRejectsAmbiguousTrustedPaths,
// LegacyCallRequiresUniquePreloadedPath) and the LSP macroLib tests in
// MacroTest.cpp.
//
// The cjo-present/library-missing path and the forged-IPC branch of issue 1734
// (missing library + colliding library already opened, scanned by bare symbol
// in the macro srv) are guarded by the negative LLT
// test_macro_pkg_attrib_1734_missing_lib.cj in this directory and by the
// compiler-side unit tests (MacroEmptyLibPathTest), since a single LLT cannot
// forge the library-loading state mid-program. LSP macroLib/legacy protected
// paths are covered by the compiler-side unit tests rather than this LLT.

import a.b.M
import a_b.M as Mb

main(): Int64 {
    @M(1)
    @Mb(2)
    return 0
}
