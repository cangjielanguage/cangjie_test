/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot return expression of internal @local! mode

// neg-LMSPEC-B-11: An internal local! object returned from a local! return type is rejected
// Intent: Pin that the return restriction applies to internal local! — an object created in the body dies with the function's region, so return x fails even against a local! return slot; acceptance turns this case red.
// Steps:
//   1. Declare: Person with a local! ctor, f(): Person @ local! holding x: Person @ local! built in the body.
//   2. Trigger: return x from f.
//   3. Assert: compile must fail, scan "cannot return expression of internal @local! mode".

class Person {
    var age: Int64 = 0
    init(this @ local!) { exclave { } }
}

func f(): Person @ local! {
    let x: Person @ local! = Person()
    return x
}

main(): Int64 {
    f()
    0
}
