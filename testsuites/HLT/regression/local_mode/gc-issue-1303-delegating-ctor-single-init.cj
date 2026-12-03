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
// ASSERT: scan deleg-tilde=1 direct-tilde=1 deleg-bang=1 direct-bang=1 deleg-quest=1 direct-quest=1

// gc-issue-1303-delegating-ctor-single-init: a delegating constructor initializes instance members exactly once
// A constructor that delegates with this() must run the member initializers exactly once, for every
// this mode pair (~local, local!, local?) in both the direct and the delegating form. Failure signal:
// if the delegating path re-runs member initializers again, every counter exceeds 1 and this case
// turns red.
// Steps:
//   1. Declare: class K with member f = tick() over a global counter and six constructors pairing each this mode with a delegating this() form.
//   2. Trigger: run the program; each of the six forms is constructed after resetting g to 0.
//   3. Assert: run prints deleg-tilde=1 direct-tilde=1 deleg-bang=1 direct-bang=1 deleg-quest=1 direct-quest=1; mapped to the ASSERT scan line.
var g: Int64 = 0
func tick(): Int64 { g = g + 1; g }

class K {
    public var f: Int64 = tick()
    init(this @ ~local) { }
    init(this @ ~local, x: Int64) { this() }
    init(this @ local!) { exclave { } }
    init(this @ local!, x: Int64) { exclave { this() } }
    init(this @ local?) { exclave { } }
    init(this @ local?, x: Int64) { exclave { this() } }
}

main(): Unit {
    g = 0; let _a = K(7) @ ~local;  let c1 = g
    g = 0; let _b = K() @ ~local;   let c2 = g
    g = 0; let _c = K(7) @ local!;  let c3 = g
    g = 0; let _d = K() @ local!;   let c4 = g
    g = 0; let _e = K(7) @ local?;  let c5 = g
    g = 0; let _f = K() @ local?;   let c6 = g
    println("deleg-tilde=${c1} direct-tilde=${c2} deleg-bang=${c3} direct-bang=${c4} deleg-quest=${c5} direct-quest=${c6}")
}
