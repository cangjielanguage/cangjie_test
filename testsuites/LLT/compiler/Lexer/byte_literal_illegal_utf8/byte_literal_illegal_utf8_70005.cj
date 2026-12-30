// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression guard for issue #2033: a byte literal containing an illegal UTF-8
// byte must report a lexer diagnostic instead of throwing std::range_error
// from an uncaught UTF8ToChar32 call and aborting the compiler.
// Covers both the early ReadUTF8Char path (0x80) and the decode path
// (surrogate ED A0 80, out-of-range F5 80 80 80), plus a valid non-ASCII
// byte literal (é) that must keep the unrecognized-char diagnostic.
// EXEC: %python -c "s=open('%f','rb').read().replace(b'AAAA00', bytes([0x80])).replace(b'BBBB01', bytes([0xED,0xA0,0x80])).replace(b'CCCC02', bytes([0xF5,0x80,0x80,0x80])).replace(b'EEEE04', bytes([0xC3,0xA9])); open('tail_70005.cj', 'wb').write(s)"
// ERRCHECK: %compiler tail_70005.cj -Woff all %diag_json 2>&1

main(): Int64 {
    let a: UInt8 = b'AAAA00'
    let b: UInt8 = b'BBBB01'
    let c: UInt8 = b'CCCC02'
    let d: UInt8 = b'EEEE04'
    return 0
}

// ASSERT: scan "DiagKind": "lex_illegal_UTF8_encoding_byte",
// ASSERT: scan "Message": "illegal byte '0b10000000' in UTF-8 encoding"
// ASSERT: scan "Message": "illegal byte '0b11101101' in UTF-8 encoding"
// ASSERT: scan "Message": "illegal byte '0b11110101' in UTF-8 encoding"
// ASSERT: scan "DiagKind": "lex_unrecognized_char_in_binary_string",
// ASSERT: scan "Message": "character in character byte literal must be ASCII"
// ASSERT: scan-not Internal Compiler Error
// ASSERT: scan-not std::range_error
