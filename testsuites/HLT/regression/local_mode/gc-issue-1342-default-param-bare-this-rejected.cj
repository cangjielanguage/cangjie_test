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

// gc-issue-1342-default-param-bare-this-rejected: a named parameter defaulting to this on a this @ local! method is rejected
// A default parameter value is an immediately called parameterless lambda and must not capture the
// @local! this, so a!: C @local! = this on func g(this @ local!) is rejected. Failure signal: if the
// default-value capture check stops covering the bare this spelling again, the method compiles and
// this case turns red.
// Steps:
//   1. Declare: class C with func g(this @ local!, a!: C @local! = this).
//   2. Trigger: compile the file.
//   3. Assert: compilation fails with "cannot capture @local! variable 'this' in default parameter" (compile stage); mapped to the EXEC-PIPE-1 scan line.
class C {
    func g(this @ local!, a!: C @local! = this): Int64 { 0 }
}

main(): Int64 {
    0
}
