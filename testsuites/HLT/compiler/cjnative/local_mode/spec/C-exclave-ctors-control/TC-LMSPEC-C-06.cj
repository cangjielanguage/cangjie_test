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
// ASSERT: scan PASS-C06-A
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-06: The exclave init sugar participates in constructor resolution and initializes fields
// Intent: Pin that a member-position exclave init declaration compiles, resolves under overloading, and completes field initialization like an ordinary exclave-forced constructor; the sugar not resolving or losing the field write turns the case red.
// Steps:
//   1. Declare: C13 with a plain ~local ctor, a local! ctor, and exclave init(this @ local!, p: String @local!, extra: Int64) writing this.name; assertion by field read-back.
//   2. Trigger: C13("cx", 3) @ local!.
//   3. Assert: scan PASS-C06-A; scan-not FAIL — name=="cx".

class C13 {
    var name: String
    init(this @ ~local) { this.name = "" }
    init(this @ local!, p: String @local!) { exclave { this.name = p } }
    exclave init(this @ local!, p: String @local!, extra: Int64) {
        this.name = p
    }
}

main(): Int64 {
    let c: C13 @local! = C13("cx", 3) @ local!
    if (c.name == "cx") {
        println("PASS-C06-A")
        return 0
    }
    println("FAIL-C06-A name=${c.name}")
    return 1
}
