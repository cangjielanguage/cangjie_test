/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot access local variable n of 'Class-N @local?' type defined outside spawn

// gc-issue-1332-spawn-localq-param-rejected: spawn capturing a @local? parameter is rejected
// A spawn body must not reference an outer local?/local! variable, and a @local? function parameter
// is such a variable; capturing n inside spawn must be rejected. Failure signal: if the spawn capture
// check keeps missing the function-parameter arm again, the spawn compiles and this case turns red.
// Steps:
//   1. Declare: func use(n: N @ local?) whose spawn body calls n.val().
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "cannot access local variable n of 'Class-N @local?' type defined outside spawn" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class N {
    let v: Int64
    init(this @ ~local, v: Int64) { this.v = v }
    func val(this @ local?): Int64 { return v }
}
func use(n: N @ local?) {
    let f = spawn {
        n.val()
    }
    println(f.get())
}
main(): Int64 {
    let a: N @ local? = N(7)
    use(a)
    0
}
