/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan 5 8 7

// TC-TLO-136: Call-operator trailing three shapes
// Intent: Pin the overloaded call operator not bypassing the judgment — operator func () is a named-entity call; plain F / Option / named-param versions all usable with trailing. Any version rejected or callback not run fails the case.
// Steps:
//   1. Declare: A's operator func ()(a: F) returns a(5); B's operator func ()(cb: ?F) unwraps h(8) else 0; Cn's operator func ()(a!: F) returns a(7).
//   2. Trigger: one trailing call each on instances a/b/c.
//   3. Assert: scan "5 8 7".

class A {
    public operator func ()(a: (Int64) -> Int64): Int64 {
        a(5)
    }
}
class B {
    public operator func ()(cb: ?(Int64) -> Int64): Int64 {
        if (let Some(h) <- cb) { h(8) } else { 0 }
    }
}
class Cn {
    public operator func ()(a!: (Int64) -> Int64): Int64 {
        a(7)
    }
}
main() {
    let a = A()
    let r1 = a { i => i + 0 }
    let b = B()
    let r2 = b { i => i + 0 }
    let c = Cn()
    let r3 = c { i => i + 0 }
    println("${r1} ${r2} ${r3}")
}
