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
// ASSERT: scan LMSPEC-G-20-PASS sv=3

// TC-LMSPEC-G-20: Class static var, static func, and static init work together
// Intent: A class static member variable takes a ~local type, a static member function is @~local, and a static init body without exclave initializes the static; the three cooperate through reads and writes. A regression in any static member kind turns this case red.
// Steps:
//   1. Declare: class static var/func/init cooperation; the body writes through the static function and reads the static variable.
//   2. Trigger: C20 { static var sv: Int64 = 0; static func setSv(n: Int64): Unit { sv = n }; static init() { sv = 1 } }; C20.setSv(3) then read C20.sv.
//   3. Assert: the run prints LMSPEC-G-20-PASS sv=3.

class C20 {
    static var sv: Int64 = 0
    static func setSv(n: Int64): Unit { sv = n }
    static init() { sv = 1 }
}

main(): Int64 {
    C20.setSv(3)
    println("LMSPEC-G-20-PASS sv=${C20.sv}")
    0
}
