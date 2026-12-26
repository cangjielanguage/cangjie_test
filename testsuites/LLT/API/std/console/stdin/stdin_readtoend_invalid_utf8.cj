/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// LEVEL: 0
// EXEC: %compiler %cmp_opt %stdx-package -o %output %f
// (Unix) RUN-EXEC-PIPE-0: printf '\326\320\316\304\n' | %run %run_opt %output %run_args 2>&1 | compare %f
// (Windows) RUN-EXEC-PIPE-0: python -c "import sys; sys.stdout.buffer.write(b'\xd6\xd0\xce\xc4\n')" | %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan size=5
// ASSERT: scan raw bytes preserved: true
// ASSERT: scan downstream IAE: true

/*
 * Test description: the deprecated Console.stdIn.readToEnd() does not throw on non-UTF-8
 * console input and keeps the raw bytes (GBK 中文 D6 D0 CE C4 plus the trailing newline)
 * instead of replacing or rejecting them.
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

func throwsOnRuneTraversal(text: String): Bool {
    var threw = false
    try {
        let _ = text.toRuneArray()
    } catch (e: IllegalArgumentException) {
        threw = true
    }
    return threw
}

main(): Int64 {
    let text = Console.stdIn.readToEnd().getOrThrow()
    println("size=${text.size}")
    println("raw bytes preserved: ${isSameBytes(text, [0xd6, 0xd0, 0xce, 0xc4, 0x0a])}")
    // Raw bytes are kept with fromUtf8Unchecked semantics, so the IAE is raised only
    // when downstream code traverses the String as Runes.
    println("downstream IAE: ${throwsOnRuneTraversal(text)}")
    return 0
}
