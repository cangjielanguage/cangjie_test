// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../../CHIROpt/pick_defination.py
// EXEC: %compiler %cmp_opt %dumpCHIRDebug %f -o unoptimized
// EXEC: %python pick_defination.py unoptimized_CHIR/[0-9]*_CreateVTable.chirtxt "class @_CN7default7DerivedE" | compare %f
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %f -o optimized
// EXEC: %python pick_defination.py optimized_CHIR/[0-9]*_CreateVTable.chirtxt "class @_CN7default7DerivedE" | compare %f
// ASSERT: scan class @_CN7default7DerivedE
// ASSERT: scan Class-_CN7default4BaseIG_E
// ASSERT: scan-not Class-_CN7default9RecursiveIG_E
// ASSERT: scan-not @recursiveValue

// Resolving Derived's ancestors asks whether Derived implements Recursive<Derived>.
// That relation in turn depends on the same extension condition. The compiler
// must terminate without assuming that the circular requirement is satisfied.
interface Recursive<T> {
    func recursiveValue(): Int64 { 23 }
}
abstract class Base<T> {}
extend<T> Base<T> <: Recursive<T> where T <: Recursive<T> {}
class Derived <: Base<Derived> {}

main(): Int64 {
    Derived()
    return 0
}
