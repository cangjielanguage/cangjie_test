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
// ASSERT: scan LMSPEC-G-28-PASS sp=9

// TC-LMSPEC-G-28: Enum static functions and static properties
// Intent: Enum static member functions are @~local and static properties are declared like class static properties; both are callable and readable on the enum type. A regression in either static member kind turns this case red.
// Steps:
//   1. Declare: enum static function and static property surface; the body calls both.
//   2. Trigger: E28 { A | B; static func mk(): E28 { A }; static prop sp: Int64 { get() { 9 } } }; e = E28.mk(); read E28.sp (expect 9).
//   3. Assert: the run prints LMSPEC-G-28-PASS sp=9.

enum E28 {
    A | B
    static func mk(): E28 { A }
    static prop sp: Int64 { get() { 9 } }
}

main(): Int64 {
    let e = E28.mk()
    println("LMSPEC-G-28-PASS sp=${E28.sp}")
    0
}
