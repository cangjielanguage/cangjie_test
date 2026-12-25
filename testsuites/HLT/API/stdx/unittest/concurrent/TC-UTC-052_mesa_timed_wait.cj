/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output --experimental --cj-pct
// RUN-EXEC-PIPE: %run_stdx %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan expired_ok=false
// ASSERT: scan relocked=true

// TC-UTC-052: a timed Monitor wait keeps Mesa semantics on expiry
// Intent: Pin that a timed wait expiring with no notifier returns false and leaves the caller able to re-lock the monitor immediately — the expiry path re-acquires the lock like a notify wake; a hang or an exception on the unlock means the Mesa re-acquire contract regressed.
// Spec: PCT doc timed wait contract (Mesa holds on the timeout path)
// Steps:
//   1. Declare: a plain main (no scenario) that locks a Monitor, waits 50ms with no notifier, unlocks, then locks again; the printed flags are the assertion surface.
//   2. Trigger: run the sequence once under --cj-pct.
//   3. Assert: scan "expired_ok=false" (the deadline expired) and "relocked=true" (the lock was re-taken cleanly after expiry).

import std.sync.*

main() {
    let m = Monitor()
    m.lock()
    let ok = m.wait(timeout: Duration.millisecond * 50)
    m.unlock()
    println("expired_ok=${ok}")
    m.lock()
    println("relocked=true")
    m.unlock()
}
