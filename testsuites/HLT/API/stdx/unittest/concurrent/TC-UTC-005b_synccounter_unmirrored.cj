/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental --cj-pct 2>&1 | compare %f
// ASSERT: scan undeclared identifier 'SyncCounter'
// EXEC: %compiler %f --experimental -o %output

// TC-UTC-005b: SyncCounter is not mirrored and fails under --cj-pct
// Intent: Pin that std.sync's SyncCounter (deliberately unmirrored) fails to compile under --cj-pct with an unresolved-identifier diagnostic, while the same source compiles without the flag; a silent fallback would break the every-use-one-error contract.
// Spec: PCT doc section 4.4 item 2 (not re-exported vocabulary)
// Steps:
//   1. Declare: the file constructs SyncCounter(0) from a wildcard std.sync import.
//   2. Trigger: compile under --cj-pct (fails), then compile with --experimental alone (succeeds).
//   3. Assert: scan "undeclared identifier 'SyncCounter'" on the flagged leg; the control leg asserts exit code 0.

import std.sync.*

main() {
    let c = SyncCounter(0)
    println("counter_up")
}
