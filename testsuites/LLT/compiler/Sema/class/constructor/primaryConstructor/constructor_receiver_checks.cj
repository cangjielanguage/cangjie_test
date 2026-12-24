// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f

abstract class Base {
    public var x: Int64 = 1
    public init(n: Int64) { x = n }
    public func f(): Int64
}
class D <: Base {
    public init(a!: Int64 = ((super)).x) { super(a) }
    public init(a: Int64, b: Int64) { super((super).x) }
    public init() { this((this).x, 0) }
    public override func f(): Int64 { (super).f() }
}
struct S {
    var v: Int64 = 0
    mut func update() { v = 1 }
    func bad() { (this).update() }
}
main() {}

/* SCAN
error: 'super' is not allowed to be used in default parameter value of the constructor
  ==> constructor_receiver_checks.cj:15:29:
   | 
15 |     public init(a!: Int64 = ((super)).x) { super(a) }
   |                             ^ 
   | 

error: 'super' is not allowed to be used in arguments of constructor call
  ==> constructor_receiver_checks.cj:16:45:
   | 
16 |     public init(a: Int64, b: Int64) { super((super).x) }
   |                                             ^ 
   | 

error: 'this' is not allowed to be used in arguments of constructor call
  ==> constructor_receiver_checks.cj:17:26:
   | 
17 |     public init() { this((this).x, 0) }
   |                          ^ 
   | 

error: abstract method 'f' cannot be accessed directly
  ==> constructor_receiver_checks.cj:18:39:
   | 
18 |     public override func f(): Int64 { (super).f() }
   |                                       ^ 
   | 

error: immutable function 'bad' cannot access mutable function 'update'
  ==> constructor_receiver_checks.cj:23:18:
   | 
23 |     func bad() { (this).update() }
   |                  ^ 
   | 

5 errors generated, 5 errors printed.
*/
