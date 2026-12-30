// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt -o %n.%suffix %f 2>&1 | compare %f

open class A0 {
    @Deprecated
    public open func k(): Unit {}
}

open class A1 <: A0 {
    public open func k(): Unit {}
}

class A2 <: A1 {
    public func k(): Unit {}
}

open class B0 {
    @Deprecated[strict: true]
    public open func k(): Unit {}
}

open class B1 <: B0 {
    public open func k(): Unit {}
}

class B2 <: B1 {
    public func k(): Unit {}
}

main(): Int64 {
    0
}


/* SCAN
warning: overridden function 'k' should be marked with @Deprecated
  ==> sema_deprecation_override_chain.cj:16:5:
   | 
16 |     public open func k(): Unit {}
   |     ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 
   # note: this warning can be suppressed by setting the compiler option `-Woff deprecated`

warning: overridden function 'k' should be marked with @Deprecated
  ==> sema_deprecation_override_chain.cj:20:5:
   | 
20 |     public func k(): Unit {}
   |     ^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 
   # note: this warning can be suppressed by setting the compiler option `-Woff deprecated`

error: overridden function 'k' should be marked with @Deprecated
  ==> sema_deprecation_override_chain.cj:29:5:
   | 
29 |     public open func k(): Unit {}
   |     ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 

error: overridden function 'k' should be marked with @Deprecated
  ==> sema_deprecation_override_chain.cj:33:5:
   | 
33 |     public func k(): Unit {}
   |     ^^^^^^^^^^^^^^^^^^^^^^^^ 
   | 

2 errors generated, 2 errors printed.
2 warnings generated, 2 warnings printed.
*/
