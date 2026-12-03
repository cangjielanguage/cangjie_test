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
// ASSERT: scan GC1391_OK

// gc-issue-1391-localq-return-bare-ctor-expr: a bare constructor expression as the body result binds to an @local? return type
// Intent: func ff(): CD @ local? whose body is the bare construction CD(1) must compile: a @~local instance flows into the @local? return slot. A rejection of the bare-expression body result turns this case red.
// Steps:
//   1. Declare: class CD with init(x: Int64); ff(): CD @ local? with body expression CD(1).
//   2. Trigger: main prints the GC1391_OK marker and returns 0.
//   3. Assert: compile succeeds and run prints GC1391_OK; a cannot-return-internal-@local?-mode diagnostic on the body expression fails the case.

class CD {
    var v: Int64 = 0
    init(x: Int64) { v = x }
}

func ff(): CD @ local? {
    CD(1)
}

main(): Int64 {
    println("GC1391_OK")
    return 0
}
