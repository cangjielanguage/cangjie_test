/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot use exclave expression in try block

// gc-issue-1343-nested-try-exclave-rejected: an exclave block inside a try inside a lambda inside an exclave is rejected
// A lambda body is a fresh ordinary scope; the try-block ban on exclave applies unchanged inside it,
// so the exclave inside try inside the lambda inside the exclave of f is rejected. Failure signal: if
// the try-block check stops descending into lambda bodies nested in exclave scopes again, the file
// compiles and this case turns red.
// Steps:
//   1. Declare: func f(x: C @ local!) whose exclave body defines lam with try { exclave { ... } } finally.
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "cannot use exclave expression in try block" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class C {
    init() {}
}

func f(x: C @ local!): Unit {
    exclave {
        let h = { y: C @ local! =>
            try {
                exclave { println("inner") }
            } finally {
                println("fin")
            }
        }
        h(x)
    }
}

main(): Int64 { 0 }
