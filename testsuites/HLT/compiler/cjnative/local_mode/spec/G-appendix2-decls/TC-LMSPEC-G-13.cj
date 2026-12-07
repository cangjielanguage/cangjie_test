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
// ASSERT: scan LMSPEC-G-13-PASS sv=3

// TC-LMSPEC-G-13: Struct static var, static func, and static init work together
// Intent: A static member variable takes a ~local type, a static member function is @~local, and a static init body without exclave initializes the static; the three cooperate through reads and writes. A regression in any static member kind turns this case red.
// Steps:
//   1. Declare: struct static var/func/init cooperation; the body writes through the static function and reads the static variable.
//   2. Trigger: S13 { static var sv: Int64 = 0; static func setSv(n: Int64): Unit { sv = n }; static init() { sv = 1 } }; S13.setSv(3) then read S13.sv.
//   3. Assert: the run prints LMSPEC-G-13-PASS sv=3.

struct S13 {
    static var sv: Int64 = 0
    static func setSv(n: Int64): Unit { sv = n }
    static init() { sv = 1 }
}

main(): Int64 {
    S13.setSv(3)
    println("LMSPEC-G-13-PASS sv=${S13.sv}")
    0
}
