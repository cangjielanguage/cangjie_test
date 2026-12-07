/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan expected data type here, got modal type

// neg-LMSPEC-A-11: A top-level global variable annotated local! is rejected
// Intent: Pin that global variables associate with no region and therefore must always carry ~local, so var G: NC @ local! at top level fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: top-level var G: NC @ local! = NC().
//   2. Trigger: the top-level declaration itself, compiled.
//   3. Assert: compile must fail, scan "expected data type here, got modal type".

class NC {
    var v: Int64 = 0
    init(this @ ~local) {}
}
var G: NC @ local! = NC()
main(): Int64 { 0 }
