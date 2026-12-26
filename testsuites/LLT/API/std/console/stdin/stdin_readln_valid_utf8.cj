/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// LEVEL: 0
// EXEC: %compiler %cmp_opt %stdx-package -o %output %f
// (Unix) RUN-EXEC-PIPE-0: echo "中文" | %run %run_opt %output %run_args 2>&1 | compare %f
// (Windows) RUN-EXEC-PIPE-0: python -c "import sys; sys.stdout.buffer.write(b'\xe4\xb8\xad\xe6\x96\x87\n')" | %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan size=6
// ASSERT: scan text preserved: true

/*
 * Test description: the tolerant scan leaves valid UTF-8 input unchanged, so the deprecated
 * Console.stdIn.readln() still returns the decoded text (中文, six bytes) as before the fix.
 */

internal import std.console.*

main(): Int64 {
    let line = Console.stdIn.readln().getOrThrow()
    println("size=${line.size}")
    println("text preserved: ${line == "中文"}")
    return 0
}
