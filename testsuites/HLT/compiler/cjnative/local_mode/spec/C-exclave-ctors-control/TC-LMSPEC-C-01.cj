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
// ASSERT: scan PASS-C01-A
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-01: Inside exclave, an external local! parameter behaves as internal and accepts an internal local! right-hand side
// Intent: Pin that within an exclave body the external-category ban is lifted — a field assignment a.name = newName with an internal local! RHS compiles and the written value is observable after the call; the compiler rejecting this assignment turns the case red.
// Steps:
//   1. Declare: Person with ~local/local! dual ctors and setAge(this @ local!, d: Int64 @local!), modify(a: Person @local!) wrapping the assignment in exclave; assertion by reading fields back.
//   2. Trigger: let newName: String @local! = "Junior" then a.name = newName inside exclave; call modify on a local! instance after setAge(30).
//   3. Assert: scan PASS-C01-A; scan-not FAIL — p.name=="Junior" and p.age==30.

class Person {
    var name: String
    var age: Int64
    init(this @ ~local) { this.name = ""; this.age = 0 }
    init(this @ local!) { exclave { this.name = ""; this.age = 0 } }
    func setAge(this @ local!, d: Int64 @local!): Unit { age = d }
}

func modify(a: Person @local!): Unit {
    exclave {
        let newName: String @local! = "Junior"
        a.name = newName
    }
}

main(): Int64 {
    let p: Person @local! = Person() @ local!
    let d: Int64 @local! = 30
    p.setAge(d)
    modify(p)
    if (p.name == "Junior" && p.age == 30) {
        println("PASS-C01-A")
        return 0
    }
    println("FAIL-C01-A name=${p.name} age=${p.age}")
    return 1
}
