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
// ASSERT: scan LMSPEC-B-09-PASS

// TC-LMSPEC-B-09: External-to-external member assignment through a local! parameter's field
// Intent: Pin that assigning one external local! parameter (b) to another external local! parameter's field (a.partner) is legal — the cross-category ban only forbids internal-to-external — with a non-Copyable field type; rejection turns the case red.
// Steps:
//   1. Declare: N and Person with local! ctors, link(a: Person @ local!, b: N @ local!) assigning a.partner = b; assertion by reading the field back.
//   2. Trigger: link(p, n) then read p.partner.w.
//   3. Assert: scan LMSPEC-B-09-PASS — p.partner.w==0.

class N {
    var w: Int64 = 0
    init() { }
    init(this @ local!) { exclave { } }
}

class Person {
    var name: String = "n"
    var partner: N = N()
    init(this @ local!) { exclave { } }
}

func link(a: Person @ local!, b: N @ local!) {
    a.partner = b
}

main(): Int64 {
    let p: Person @ local! = Person()
    let n: N @ local! = N()
    link(p, n)
    println("LMSPEC-B-09-PASS ${p.partner.w}")
    0
}
