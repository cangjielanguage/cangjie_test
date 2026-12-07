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

// neg-LMSPEC-A-12: A top-level global variable annotated local? is rejected
// Intent: Pin that a global variable may carry only ~local — local? is also illegal because it still implies a possible region constraint — so var G2: String @ local? at top level fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: top-level var G2: String @ local? = "s".
//   2. Trigger: the top-level declaration itself, compiled.
//   3. Assert: compile must fail, scan "expected data type here, got modal type".

var G2: String @ local? = "s"
main(): Int64 { 0 }
