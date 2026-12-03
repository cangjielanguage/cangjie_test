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
// ASSERT: scan GC1369_OK

// gc-issue-1369-exclave-return-option-chaining: return of an option-chaining call compiles inside an exclave body
// Intent: Inside an exclave body whose enclosing function returns ?C @local!, the statement return a?.self2(), an option-chaining call whose member function takes this @ local!, must compile, same as the bare expression form a?.self2(). A rejection of the return spelling alone turns this case red.
// Steps:
//   1. Declare: class C with a this @ local! constructor and func self2(this @ local!): C @local!; f(a: ?C @local!): ?C @local! whose exclave body returns a?.self2().
//   2. Trigger: main prints the GC1369_OK marker; the pinned face is compilation of f.
//   3. Assert: compile succeeds and run prints GC1369_OK; a compile-time rejection of the return-of-option-chaining form fails the case.

class C {
    let x: Int64 = 1
    init(this @ local!) {
        exclave { }
    }
    func self2(this @ local!): C @local! {
        return this
    }
}

func f(a: ?C @local!): ?C @local! {
    exclave {
        return a?.self2()
    }
}

main(): Int64 {
    println("GC1369_OK")
    0
}
