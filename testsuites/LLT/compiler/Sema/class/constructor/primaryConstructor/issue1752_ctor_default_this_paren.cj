// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f

class C {
    var y: Int64 = 0

    init(a!: Int64 = (this).y) {
        y = a
    }
}

class D {
    var o: C = C()

    init(a!: Int64 = ((this)).o.y) {
        y = a
    }

    var y: Int64 = 0
}

class E {
    var o: C = C()
    init(a!: Int64 = this.o.y) {}
}

main(): Unit {}

/* SCAN
error: 'this' is not allowed to be used in default parameter value of the constructor
  ==> issue1752_ctor_default_this_paren.cj:12:22:
   | 
12 |     init(a!: Int64 = (this).y) {
   |                      ^ 
   | 

error: 'this' is not allowed to be used in default parameter value of the constructor
  ==> issue1752_ctor_default_this_paren.cj:20:22:
   | 
20 |     init(a!: Int64 = ((this)).o.y) {
   |                      ^ 
   | 

error: 'this' is not allowed to be used in default parameter value of the constructor
  ==> issue1752_ctor_default_this_paren.cj:29:22:
   | 
29 |     init(a!: Int64 = this.o.y) {}
   |                      ^ 
   | 

3 errors generated, 3 errors printed.
*/
