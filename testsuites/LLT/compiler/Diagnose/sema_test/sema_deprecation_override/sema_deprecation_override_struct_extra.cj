// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt -o %n.%suffix %f 2>&1 | compare %f

interface I1 {
    @Deprecated[strict: false]
    func f(): Unit
}

interface I2 {
    @Deprecated[strict: true]
    func f(): Unit
}

struct S <: I1 & I2 {
    public func f(): Unit {}
}

struct T <: I2 & I1 {
    public func f(): Unit {}
}

interface IW {
    @Deprecated[strict: true]
    func g(): Unit
}

struct SW <: IW {
    @Deprecated[strict: false]
    public func g(): Unit {}
}

interface IE {
    @Deprecated[strict: true]
    func h(): Unit
}

enum E <: IE {
    | A

    public func h(): Unit {}
}

interface IX {
    @Deprecated[strict: true]
    func k(): Unit
}

struct X {}

extend X <: IX {
    public func k(): Unit {}
}

open class BaseS {
    public open mut prop p: Int64 {
        get() {
            0
        }
        @Deprecated[strict: true]
        set(_) {}
    }
}

class DerS <: BaseS {
    public override mut prop p: Int64 {
        get() {
            1
        }
        set(_) {}
    }
}

main() {}

/* SCAN
error: overridden function 'f' should be marked with @Deprecated
  ==> sema_deprecation_override_struct_extra.cj:21:5:
   | 
21 |     public func f(): Unit {}
   |     ^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 

error: overridden function 'f' should be marked with @Deprecated
  ==> sema_deprecation_override_struct_extra.cj:25:5:
   | 
25 |     public func f(): Unit {}
   |     ^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 

error: strictness of @Deprecated can not be weaken on inheritors
  ==> sema_deprecation_override_struct_extra.cj:35:5:
   | 
35 |     public func g(): Unit {}
   |     ^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 

error: overridden function 'h' should be marked with @Deprecated
  ==> sema_deprecation_override_struct_extra.cj:46:5:
   | 
46 |     public func h(): Unit {}
   |     ^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 

error: overridden function 'k' should be marked with @Deprecated
  ==> sema_deprecation_override_struct_extra.cj:57:5:
   | 
57 |     public func k(): Unit {}
   |     ^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 

error: overridden setter 'set' should be marked with @Deprecated
  ==> sema_deprecation_override_struct_extra.cj:75:9:
   | 
75 |         set(_) {}
   |         ^^^^^^^^^ 
   | 

6 errors generated, 6 errors printed.
*/
