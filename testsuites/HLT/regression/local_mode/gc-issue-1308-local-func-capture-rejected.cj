/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot capture @local? variable 'read'

// gc-issue-1308-local-func-capture-rejected: a @~local local function capturing a @local? local function is rejected
// A @~local local function must not capture and call a @local? local function that itself captures a
// local? value; the capture walk must reach local function targets, not only variables. Failure
// signal: if the capture walk starts skipping local function targets again, user compiles, the
// returned closure reads a dangling x at runtime and this case turns red.
// Steps:
//   1. Declare: outer() declaring @local? func read capturing x and @~local func user calling read().
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "cannot capture @local? variable 'read' in @~local function" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class Foo {
    var v: Int64 = 0
    init(this @ local!) { exclave { v = 42 } }
}

func mk(): Foo @ local! {
    exclave { return Foo() @local! }
}

func outer(): () -> Int64 {
    let x: Foo @ local? = mk()
    @local? func read(): Int64 { return x.v }
    func user(): Int64 {
        return read()
        // assigning the function value first and calling it later was also missed by the check:
        // let r = read()
        // return r()
    }
    return user
}

main(): Int64 {
    let f = outer()
    println(f())
    0
}
