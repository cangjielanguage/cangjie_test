// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %python -c "open('tail.cj', 'wb').write(open('%f', 'rb').read().replace(b'PLACE' + b'HOLDER', bytes([0xF0])))"
// ERRCHECK: %compiler tail.cj -Woff all %diag_json 2>&1

main() {
    let truncated = "PLACEHOLDER"
    let empty = "\u{}"
    let firstSurrogate = "\u{D800}"
    let lastSurrogate = "\u{DFFF}"
    let tooManyDigits = "\u{100000000}"
    let missingBrace = "\u{41"
}

// ASSERT: scan "DiagKind": "lex_illegal_UTF8_encoding_byte",
// ASSERT: scan "DiagKind": "lex_expected_digit",
// ASSERT: scan-2 "DiagKind": "lex_illegal_uni_character_literal",
// ASSERT: scan "DiagKind": "lex_expected_right_bracket",
// ASSERT: scan "DiagKind": "lex_expected_right_bracket_or_hexadecimal",
// ASSERT: scan "Errors": 6,
