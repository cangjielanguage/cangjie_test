/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE: %compiler --help 2>&1 | compare %f
// ASSERT: scan Enable PCT model-check mode
// ASSERT: scan reroute sleep to virtual time

// TC-UTC-001a: cjc help text advertises the --cj-pct option
// Intent: Pin that the nightly cjc help carries the PCT option line naming the std.sync remap and the virtual-time sleep reroute; the line going missing means the flag contract left the toolchain surface.
// Spec: PCT doc section 4.4 (compiler counterpart OPTION block)
// Steps:
//   1. Declare: the framework pipes cjc --help output into compare against the anchors below.
//   2. Trigger: run cjc --help and scan its text.
//   3. Assert: scan "Enable PCT model-check mode" and "reroute sleep to virtual time" — both phrases sit in the documented option description.

// The case body is empty: the subject is the compiler help text itself.
