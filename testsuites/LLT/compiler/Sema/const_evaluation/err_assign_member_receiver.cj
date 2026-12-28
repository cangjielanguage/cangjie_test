// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

class Holder {
    var s: S

    init(s: S) {
        this.s = s
    }
}

func impure(): Holder {
    println("IMPURE")
    Holder(S(0))
}

struct S {
    var x: Int64 = 0
    var y: Int64 = 0

    const init() {
        x = 0
        y = 0
        impure().s.x = 99
        impure().s.x++
        impure().s.x += 1
        (impure().s.x, y) = (1, 2)
        let f = {=> impure().s.x = 1}
        f()
    }

    // Construct the impure receiver without re-entering the const initializer.
    init(_: Int64) {}
}

const c = S()

main() {}

/* SCAN
error: expected 'const' expression
  ==> err_assign_member_receiver.cj:29:9:
   | 
29 |         impure().s.x = 99
   |         ^^^^^^^^^^^^^^^^^ 
   | 

error: expected 'const' expression
  ==> err_assign_member_receiver.cj:30:9:
   | 
30 |         impure().s.x++
   |         ^^^^^^^^^^^^^^ 
   | 

error: expected 'const' expression
  ==> err_assign_member_receiver.cj:31:9:
   | 
31 |         impure().s.x += 1
   |         ^^^^^^^^^^^^^^^^^ 
   | 

error: expected 'const' expression
  ==> err_assign_member_receiver.cj:32:10:
   | 
32 |         (impure().s.x, y) = (1, 2)
   |          ^^^^^^^^^^^^ 
   | 

error: expected 'const' expression
  ==> err_assign_member_receiver.cj:33:21:
   | 
33 |         let f = {=> impure().s.x = 1}
   |                     ^^^^^^^^^^^^^^^^ 
   | 

5 errors generated, 5 errors printed.
*/
