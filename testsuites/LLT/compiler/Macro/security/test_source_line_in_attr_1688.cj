// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: test_source_line_in_attr_1688_m.lib.cj %n.expect.out
// EXEC: %compiler -Woff unused %cmp_macro test_source_line_in_attr_1688_m.lib.cj
// EXEC: %run_macro %compiler %cmp_opt --debug-macro %f -o %output
// EXEC: %run %run_opt %output > %n.%realOut 2>&1
// EXEC: %diff %n.expect.out %n.%realOut

// Guard for issue 1688: ExpandBuildInMacro erased attrTokens before reading
// begin->Begin().line, so @sourceLine() expanded to a stale line number.
// Both calls below must report the line where @sourceLine() appears (line 22
// for the first, line 26 for the second); before the fix the first printed a
// wrong line while the second happened to be right.

import m_line.*

main() {
    @AttrLine[@sourceLine() /*
    gap line 23
    gap line 24
    */ + 0](0)
    @AttrLine[@sourceLine()](0)
}
