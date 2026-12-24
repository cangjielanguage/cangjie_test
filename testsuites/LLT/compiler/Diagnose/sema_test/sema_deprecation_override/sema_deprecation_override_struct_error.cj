// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt -o %n.%suffix %f 2>&1 | compare %f

interface I {
    @Deprecated[strict: true]
    func f(): Unit
}

struct S <: I {
    public func f(): Unit {}
}

interface I2 {
    @Deprecated[strict: true]
    func g(): Unit
}

struct S2 <: I2 {
    @Deprecated[strict: true]
    public func g(): Unit {}
}

interface IBase {
    @Deprecated[strict: true]
    func h(): Unit
}

interface ISub <: IBase {}

struct S3 <: ISub {
    public func h(): Unit {}
}

open class A0 {
    @Deprecated[strict: true]
    public open func k(): Unit {}
}

open class A1 <: A0 {}

class A2 <: A1 {
    public func k(): Unit {}
}

interface IP {
    @Deprecated[strict: true]
    prop p: Int64 {
        get() {
            0
        }
    }
}

interface ISP <: IP {}

struct SP <: ISP {
    public prop p: Int64 {
        get() {
            1
        }
    }
}

main() {}

/* SCAN
error: overridden function 'f' should be marked with @Deprecated
  ==> sema_deprecation_override_struct_error.cj:16:5:
   | 
16 |     public func f(): Unit {}
   |     ^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 

error: overridden function 'h' should be marked with @Deprecated
  ==> sema_deprecation_override_struct_error.cj:37:5:
   | 
37 |     public func h(): Unit {}
   |     ^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 

error: overridden function 'k' should be marked with @Deprecated
  ==> sema_deprecation_override_struct_error.cj:48:5:
   | 
48 |     public func k(): Unit {}
   |     ^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 

error: overridden property 'p' should be marked with @Deprecated
  ==> sema_deprecation_override_struct_error.cj:63:5:
   | 
63 |       public prop p: Int64 {
   |  _____^
64 | |         get() {
   | | ...
67 | |     }
   | |_____^
   | 

4 errors generated, 4 errors printed.
*/
