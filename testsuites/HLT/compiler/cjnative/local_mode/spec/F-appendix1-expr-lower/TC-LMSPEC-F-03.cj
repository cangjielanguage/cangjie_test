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
// ASSERT: scan PASS-F-03

// TC-LMSPEC-F-03: A demode field is always ~local and takes a ~local write on a @local! instance
// Intent: A field declared with the demode modifier does not follow the instance mode: on a @local! instance the demode field accepts a ~local right-hand side and reads back. A regression that makes the demode field follow the instance mode turns this case red.
// Steps:
//   1. Declare: the demode exemption arm of member access; the body writes and reads the field on a @local! instance.
//   2. Trigger: w = W() @local!; w.d = NC(7) (NC via init(this @ ~local, v: Int64), a ~local right value); read w.d.v.
//   3. Assert: the run prints PASS-F-03 v=7.

class NC {
    let v: Int64
    init(this @ ~local, v: Int64) { this.v = v }
    init(this @ local!, v: Int64) { exclave { this.v = v } }
}
class W {
    demode var d: NC
    init(this @ ~local) { d = NC(0) }
    init(this @ local!) { exclave { d = NC(0) } }
}
main(): Int64 {
    let w = W() @local!
    w.d = NC(7)
    println("PASS-F-03 v=${w.d.v}")
    0
}

