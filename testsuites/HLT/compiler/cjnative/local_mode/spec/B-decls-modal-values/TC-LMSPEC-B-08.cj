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
// ASSERT: scan LMSPEC-B-08-PASS

// TC-LMSPEC-B-08: External local! parameters — direct return legal, internal value writing an external field legal inside exclave
// Intent: Pin that a function may return one of its external local! parameters directly and that, inside an exclave, an internal local! value may be assigned to an external parameter's field; either face rejected turns the case red.
// Steps:
//   1. Declare: Person with a local! ctor, pick(a, b: Person @ local!): Person @ local! returning b, rename(a) assigning an internal local! string to a.name inside exclave; assertion by reading back fields.
//   2. Trigger: z = pick(x, y) then rename(z); read z.age and z.name.
//   3. Assert: scan LMSPEC-B-08-PASS — z.age==5 and z.name=="Junior".

class Person {
    var name: String = "n"
    var age: Int64 = 0
    init(this @ local!, a: Int64) { exclave { age = a } }
}

func pick(a: Person @ local!, b: Person @ local!): Person @ local! {
    return b
}

func rename(a: Person @ local!) {
    exclave {
        let newName: String @ local! = "Junior"
        a.name = newName
    }
}

main(): Int64 {
    let x: Person @ local! = Person(3)
    let y: Person @ local! = Person(5)
    let z: Person @ local! = pick(x, y)
    rename(z)
    println("LMSPEC-B-08-PASS ${z.age} ${z.name}")
    0
}
