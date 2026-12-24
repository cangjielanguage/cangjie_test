// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: test_source_file_pkg_in_attr_1688_m.lib.cj %n.expect.out
// EXEC: %compiler -Woff unused %cmp_macro test_source_file_pkg_in_attr_1688_m.lib.cj
// EXEC: %run_macro %compiler %cmp_opt --debug-macro %f -o %output
// EXEC: %run %run_opt %output > %n.%realOut 2>&1
// EXEC: %diff %n.expect.out %n.%realOut

// Companion guard for issue 1688: ExpandBuildInMacro must expand the other
// builtin attr macros @sourceFile() and @sourcePackage() inside a macro
// attribute too. The first call keeps both macros in the middle of the attr
// tokens (replace path), the second puts @sourceFile() at the end (append
// path); a multi-line comment exercises attribute tokens spanning several
// lines like in test_source_line_in_attr_1688.cj.

import m_fp.*

main() {
    @AttrBool[@sourceFile().endsWith(".cj") /*
    gap line
    */ && @sourcePackage() == "default"](0)
    @AttrBool[@sourcePackage() == "default" && @sourceFile().size > 0](0)
}
