/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan LMSPEC-A-03-PASS
// ASSERT: scan-not LMSPEC-A-03-FAIL

// TC-LMSPEC-A-03: VArray is a datatype production and carries a modal annotation
// Intent: Pin that VArray<Int64, $2> @ ~local is a legal variable type whose elements read back correctly; rejection of the spelling or wrong element values turn the case red.
// Steps:
//   1. Declare: one local of type VArray<Int64, $2> @ ~local; assertion by element equality (compiling alone proves nothing).
//   2. Trigger: let va: VArray<Int64, $2> @ ~local = [1, 2].
//   3. Assert: scan LMSPEC-A-03-PASS; scan-not LMSPEC-A-03-FAIL — va[0]==1 and va[1]==2.

func f() {
    let va: VArray<Int64, $2> @ ~local = [1, 2]
    let ok = va[0] == 1 && va[1] == 2
    if (ok) {
        println("LMSPEC-A-03-PASS")
    } else {
        println("LMSPEC-A-03-FAIL")
    }
}
main(): Int64 { f(); 0 }
