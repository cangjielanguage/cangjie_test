/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot jump out of an exclave expression

// gc-issue-1334-while-exclave-break-rejected: break inside an exclave body wrapped in a while loop is rejected
// An exclave body is the end of its associated function body; wrapping the exclave in a while loop
// must not make break inside it a legal jump, since it would leave both the loop and the exclave.
// Failure signal: if the break escapes the exclave again, the control flow runs past the exclave end
// and this case turns red.
// Steps:
//   1. Declare: func f1(p: Person @ local!) with while (i < 3) { exclave { p.name = "x"; break } }.
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "cannot jump out of an exclave expression" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class Person {
    var name: String
    init(this @ ~local, n: String) { this.name = n }
    init(this @ local!, n: String @local!) { exclave { this.name = n } }
}
func f1(p: Person @ local!) {
    var i = 0
    while (i < 3) {
        i += 1
        exclave {
            p.name = "x"
            break
        }
    }
    println("after loop i=${i}")
}
main(): Int64 {
    let p: Person @ local! = Person("A") @ local!
    f1(p)
    println("main done")
    0
}
