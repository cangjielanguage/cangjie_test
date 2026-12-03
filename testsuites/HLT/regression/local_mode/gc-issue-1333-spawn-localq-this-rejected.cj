/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot access local variable this of 'Class-N @local?' type defined outside spawn

// gc-issue-1333-spawn-localq-this-rejected: spawn capturing this @ local? is rejected
// this in a @local? method is an outer local? value; a spawn body referencing this.v must be rejected
// like any other outer capture. Failure signal: if the spawn capture check keeps bailing out on
// this/super receivers again, the spawn compiles and this case turns red.
// Steps:
//   1. Declare: N.val(this @ local?) whose spawn body reads this.v.
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "cannot access local variable this of 'Class-N @local?' type defined outside spawn" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class N {
    let v: Int64
    init(this @ ~local, v: Int64) { this.v = v }
    func val(this @ local?): Int64 {
        let f = spawn {
            this.v
        }
        return f.get()
    }
}
main(): Int64 {
    let a: N @ local? = N(7)
    println(a.val())
    0
}
