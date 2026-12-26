/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// LEVEL: 0
// EXEC: %compiler %cmp_opt %stdx-package -o %output %f
// (Unix) RUN-EXEC-PIPE-0: printf '\302\242aaaaaaaaaaaaaaaaaaaaaaaaaaaaa\n\302' | %run %run_opt %output %run_args 2>&1 | compare %f
// (Windows) RUN-EXEC-PIPE-0: python -c "import sys; sys.stdout.buffer.write(b'\xc2\xa2' + b'a' * 29 + b'\n\xc2')" | %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan line size=31
// ASSERT: scan completion size=2
// ASSERT: scan completion raw bytes preserved: true
// ASSERT: scan eof: true

/*
 * Test description: after a 32-byte line fills the buffer, the next readUntil(r'¢') reuses
 * the buffered 0xa2 continuation byte to complete the final 0xc2 lead byte and returns both
 * bytes, preserving the behavior of Rune.fromUtf8(buffer, byteOffset).
 */

internal import std.env.*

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
    let line = getStdIn().readln().getOrThrow()
    println("line size=${line.size}")
    let completed = getStdIn().readUntil(r'¢').getOrThrow()
    println("completion size=${completed.size}")
    println("completion raw bytes preserved: ${isSameBytes(completed, [0xc2, 0xa2])}")
    println("eof: ${getStdIn().readUntil(r'¢').isNone()}")
    return 0
}
