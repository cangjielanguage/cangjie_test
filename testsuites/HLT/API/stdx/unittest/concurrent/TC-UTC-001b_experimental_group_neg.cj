/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %f --cj-pct 2>&1 | compare %f
// ASSERT: scan --cj-pct is an experimental feature
// ASSERT: scan option is required to enable experimental features

// TC-UTC-001b: --cj-pct without --experimental fails at option validation
// Intent: Pin that --cj-pct belongs to the experimental option group: compiling with the flag alone fails before compilation with the experimental-feature diagnostic; the diagnostic disappearing (or the compile succeeding) means the flag left the experimental group.
// Spec: PCT doc section 4.4 (--experimental --cj-pct pairing)
// Steps:
//   1. Declare: the case file imports the concurrent package so the subject source is a real consumer; no runtime runs.
//   2. Trigger: compile the file with --cj-pct but without --experimental.
//   3. Assert: scan "--cj-pct is an experimental feature" and "option is required to enable experimental features" — both sit in the option-validation error printed before any semantic diagnostic.

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    let m = Mutex()
    m.lock()
    m.unlock()
    println("ok")
}
