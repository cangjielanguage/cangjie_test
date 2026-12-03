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
// ASSERT: scan GC1361_OK

// gc-issue-1361-exclave-return-trailing-closure: return with a trailing-closure call compiles inside an exclave body
// Intent: Inside an exclave body whose enclosing function returns Nq @ local!, the statement return g(nq) { => 0 }, a trailing-lambda call of an @local!-parameter function, must compile, same as the bare expression form g(nq) { => 0 }. A rejection of the return spelling alone turns this case red.
// Steps:
//   1. Declare: class Nq with a this @ local! constructor; g(nq: Nq @ local!, fn: () -> Int64): Nq @ local!; f(nq: Nq @ local!): Nq @ local! whose exclave body returns g(nq) { => 0 }.
//   2. Trigger: main calls f(Nq(1) @local!) and prints the GC1361_OK marker.
//   3. Assert: compile succeeds and run prints GC1361_OK; a compile-time rejection of the return-with-trailing-closure form fails the case.

class Nq {
    var v: Int64 = 0
    init() { v = 1 }
    init(this @ local!, t: Int64) { exclave { v = t } }
}

func g(nq: Nq @ local!, fn: () -> Int64): Nq @ local! {
    return nq
}

func f(nq: Nq @ local!): Nq @ local! {
    exclave {
        return g(nq) { =>
            0
        }
    }
}

main(): Int64 {
    let x = f(Nq(1) @local!)
    println("GC1361_OK")
    0
}
