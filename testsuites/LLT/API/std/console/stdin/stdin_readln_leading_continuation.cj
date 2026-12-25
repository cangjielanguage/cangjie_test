/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// LEVEL: 0
// EXEC: %compiler %cmp_opt %stdx-package -o %output %f
// (Unix) RUN-EXEC-PIPE-0: printf '\200\n\200\r\n' | %run %run_opt %output %run_args 2>&1 | compare %f
// (Windows) RUN-EXEC-PIPE-0: python -c "import sys; sys.stdout.buffer.write(b'\x80\n\x80\r\n')" | %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan lf size=1
// ASSERT: scan lf raw bytes preserved: true
// ASSERT: scan crlf size=1
// ASSERT: scan crlf raw bytes preserved: true
// ASSERT: scan eof: true

/*
 * Test description: the deprecated Console.stdIn.readln() strips trailing line endings from
 * a line that starts with a continuation byte without rejecting the invalid UTF-8 byte.
 */

internal import std.console.*

func isSameBytes(text: String, expected: Array<Byte>): Bool {
    if (text.size != expected.size) {
        return false
    }
    for (i in 0..expected.size) {
        if (text[i] != expected[i]) {
            return false
        }
    }
    return true
}

main(): Int64 {
    let lf = Console.stdIn.readln().getOrThrow()
    println("lf size=${lf.size}")
    println("lf raw bytes preserved: ${isSameBytes(lf, [0x80])}")
    let crlf = Console.stdIn.readln().getOrThrow()
    println("crlf size=${crlf.size}")
    println("crlf raw bytes preserved: ${isSameBytes(crlf, [0x80])}")
    println("eof: ${Console.stdIn.readln().isNone()}")
    return 0
}
