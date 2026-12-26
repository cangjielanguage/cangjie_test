// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.pkg.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt %n.pkg.cj -o libpk2.a
// EXEC-PIPE-1: %compiler %cmp_opt %n.cj -o %output 2>&1 | compare %f

import pk2
import pk2.fn

let g1 = callQualified()
let g2 = 42
let g3 = callAfterDirectAssignment()
let g4 = 43
let g5 = assignOnly()
let g6 = 44

func callQualified(): Int64 {
    pk2.fn = {=> g2}
    pk2.fn()
}

func callAfterDirectAssignment(): Int64 {
    fn = {=> g4}
    pk2.fn()
}

func assignOnly(): Int64 {
    pk2.fn = {=> g6}
    0
}

main() {}

// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g1'
// ASSERT: scan global/static variable 'g4' is used before initialization during initializing 'g3'
// ASSERT: scan-not 'g6'
// ASSERT: scan 2 errors generated
