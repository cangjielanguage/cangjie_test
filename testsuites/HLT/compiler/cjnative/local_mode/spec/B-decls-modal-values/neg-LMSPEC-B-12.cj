/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot assign internal @local! expression to expression of 'external Struct-String @local!' type

// neg-LMSPEC-B-12: An internal local! right-hand side assigned to an external left-hand side is rejected
// Intent: Pin that assigning an internal local! value (declared in the body) to an external local! parameter's field is forbidden outside exclave — the internal object would outlive its region through the caller-visible field — so a.name = newName fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: Person with a local! ctor, modify(a: Person @ local!) holding newName: String @ local! declared in the body.
//   2. Trigger: a.name = newName inside modify (no exclave wrapper).
//   3. Assert: compile must fail, scan "cannot assign internal @local! expression to expression of 'external Struct-String @local!' type".

class Person {
    var name: String = "n"
    init(this @ local!) { exclave { } }
}

func modify(a: Person @ local!) {
    let newName: String @ local! = "Junior"
    a.name = newName
}

main(): Int64 {
    let p: Person @ local! = Person()
    modify(p)
    println(p.name)
    0
}
