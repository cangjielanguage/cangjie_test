/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental --cj-pct 2>&1 | compare %f
// ASSERT: scan extra argument given for parameter list
// EXEC: %compiler %f --experimental -o %output

// TC-UTC-005d: the memory-ordering store overload fails under --cj-pct
// Intent: Pin that the memory-ordering store overload (the MemoryOrder vocabulary is deliberately not mirrored) fails to compile under --cj-pct — the mirrored atomic wrapper has no ordering overload, so the call site is rejected; the same source compiles without the flag on the real std.sync overloads. A compiling flagged leg would mean an ordering fallback leaked through.
// Spec: PCT doc section 4.4 item 2 (deprecated memory-order vocabulary not re-exported)
// Steps:
//   1. Declare: the file calls a.store(1, memoryOrder: MemoryOrder.SeqCst) on an AtomicInt64 from a wildcard std.sync import; the mirror's store takes the value only.
//   2. Trigger: compile under --cj-pct (fails at the call site), then compile with --experimental alone (succeeds on the real std.sync overload).
//   3. Assert: scan "extra argument given for parameter list" on the flagged leg; the control leg asserts exit code 0.

import std.sync.*

main() {
    let a = AtomicInt64(0)
    a.store(1, memoryOrder: MemoryOrder.SeqCst)
    println("stored")
}
