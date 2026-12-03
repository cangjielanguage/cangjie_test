/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan cannot assign to member of @local? value of non copy type

// neg-LMSPEC-C-18: Field assignment to a local? object inside a regular method is rejected
// Intent: Pin that the field-write exemption for local? objects holds only at constructor positions — in a method body, this @ local? writing a non-Copyable class field fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: Holder with attach(this @ local?, c: Child @local!) assigning this.child, Child a plain ~local class.
//   2. Trigger: h.attach(c) with h: Holder @local?.
//   3. Assert: compile must fail, scan "cannot assign to member of @local? value of non copy type".

class Child {
    var tag: Int64
    init(this @ ~local) { this.tag = 0 }
}

class Holder {
    var child: Child
    init(this @ ~local) { this.child = Child() }
    func attach(this @ local?, c: Child @local!): Unit {
        this.child = c
    }
}

main(): Int64 {
    let h: Holder @local? = Holder()
    let c: Child @local! = Child() @ local!
    h.attach(c)
    0
}
