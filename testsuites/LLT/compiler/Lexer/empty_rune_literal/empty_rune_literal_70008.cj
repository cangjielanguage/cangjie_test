// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression guard for issue #2051: an empty double-quoted rune literal `r""`
// must report the regular "expected one character" lexer diagnostic instead
// of hitting the single-quote hardcoded assertion (debug abort / release
// misreporting "unterminated rune literal").
// ERRCHECK: %compiler %f %cmp_opt %diag_json 2>&1

main() {
    let c = r""
}

// ASSERT: scan "DiagKind": "lex_expected_character_in_char_literal",
// ASSERT: scan "Message": "expected one character in rune literal"
// ASSERT: scan "Errors": 1,
// ASSERT: scan-not "DiagKind": "lex_unterminated_char_literal"
// ASSERT: scan-not Internal Compiler Error
