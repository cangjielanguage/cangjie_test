/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */


// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot capture @local! variable

// gc-issue-1282-default-param-explicit-this-capture: an explicit this.v default parameter value on a this @ local! method is rejected
// A default parameter value is an immediately called parameterless lambda and must not capture
// the non-Copyable @local! this, no matter whether the capture is spelled explicitly (this.v) or
// implicitly (v). Failure signal: if the capture check starts trusting the explicit member-access
// spelling again, the illegal capture compiles and this case turns red.
// Steps:
//   1. Declare: class C with a this @ local! method g whose named parameter a! defaults to this.v.
//   2. Trigger: compile the file, whose body holds the declaration itself.
//   3. Assert: compilation fails with "cannot capture @local! variable 'this' in default parameter" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class C {
    var v: Int64 = 0
    func g(this @ local!, a!: Int64 = this.v): Int64 {
        a
    }
}

main(): Int64 {
    0
}
