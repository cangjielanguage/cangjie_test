// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../../CHIROpt/pick_defination.py
// EXEC: %compiler %cmp_opt %dumpCHIRDebug -Woff all %f -o unoptimized
// EXEC: %python pick_defination.py unoptimized_CHIR/[0-9]*_CreateVTable.chirtxt "extend @_CN7default7DerivedE <: Class-_CN7default5ValueE" > %n.o0.tables
// EXEC: %python pick_defination.py unoptimized_CHIR/[0-9]*_CreateVTable.chirtxt "extend @_CN7default14DerivedDefaultE <: Class-_CN7default12DefaultValueE" >> %n.o0.tables
// EXEC: %python pick_defination.py unoptimized_CHIR/[0-9]*_CreateVTable.chirtxt "extend @_CN7default12DerivedFixedE <: Class-_CN7default5ValueE" >> %n.o0.tables
// EXEC: %python pick_defination.py unoptimized_CHIR/[0-9]*_CreateVTable.chirtxt "extend<[^\n]* @_CN7default14GenericDerivedIG_E<[^\n]*> <: Class-_CN7default5ValueE" --regex >> %n.o0.tables
// EXEC: compare %f < %n.o0.tables
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug -Woff all %f -o optimized
// EXEC: %python pick_defination.py optimized_CHIR/[0-9]*_CreateVTable.chirtxt "extend @_CN7default7DerivedE <: Class-_CN7default5ValueE" > %n.o2.tables
// EXEC: %python pick_defination.py optimized_CHIR/[0-9]*_CreateVTable.chirtxt "extend @_CN7default14DerivedDefaultE <: Class-_CN7default12DefaultValueE" >> %n.o2.tables
// EXEC: %python pick_defination.py optimized_CHIR/[0-9]*_CreateVTable.chirtxt "extend @_CN7default12DerivedFixedE <: Class-_CN7default5ValueE" >> %n.o2.tables
// EXEC: %python pick_defination.py optimized_CHIR/[0-9]*_CreateVTable.chirtxt "extend<[^\n]* @_CN7default14GenericDerivedIG_E<[^\n]*> <: Class-_CN7default5ValueE" --regex >> %n.o2.tables
// EXEC: compare %f < %n.o2.tables
// ASSERT: scan-begin extend @_CN7default7DerivedE <: Class-_CN7default5ValueE
// ASSERT: regex-next func @_CVN7defaultX\S*4BaseIG_E5valueHv
// ASSERT: scan-next vtable {
// ASSERT: scan-next Class-_CN7default5ValueE {
// ASSERT: regex-next @value\(Class-_CN7default5ValueE&\) -> Unit => @_CV?N7defaultX\S*4BaseIG_E5valueHv
// ASSERT: scan-begin extend @_CN7default14DerivedDefaultE <: Class-_CN7default12DefaultValueE
// ASSERT: regex-next func @_CVN7defaultX\S*4BaseIG_E5valueHv
// ASSERT: scan-next vtable {
// ASSERT: scan-next Class-_CN7default12DefaultValueE {
// ASSERT: regex-next @value\(Class-_CN7default12DefaultValueE&\) -> Unit => @_CV?N7defaultX\S*4BaseIG_E5valueHv
// ASSERT: scan-begin extend @_CN7default12DerivedFixedE <: Class-_CN7default5ValueE
// ASSERT: scan-next vtable {
// ASSERT: scan-next Class-_CN7default5ValueE {
// ASSERT: regex-next @value\(Class-_CN7default5ValueE&\) -> Unit => @_CV?N7defaultX\S*5FixedI\S*5valueHv
// ASSERT: regex-begin extend<[^\n]* @_CN7default14GenericDerivedIG_E<[^\n]*> <: Class-_CN7default5ValueE
// ASSERT: regex-next func @_CVN7defaultX\S*4BaseIG_E5valueHv
// ASSERT: scan-next vtable {
// ASSERT: scan-next Class-_CN7default5ValueE {
// ASSERT: regex-next @value\(Class-_CN7default5ValueE&\) -> Unit => @_CV?N7defaultX\S*4BaseIG_E5valueHv

interface Marker {}
class Good <: Marker {}
interface Value { func value(): Int64 }
interface DefaultValue { func value(): Int64 { 1 } }

open class Base<T> {}
extend<T> Base<T> where T <: Marker {
    public func value(): Int64 { 41 }
}
class Derived <: Base<Good> {}
extend Derived <: Value {}
class DerivedDefault <: Base<Good> {}
extend DerivedDefault <: DefaultValue {}

open class Fixed<T> {}
extend Fixed<Int64> {
    public func value(): Int64 { 42 }
}
class DerivedFixed <: Fixed<Int64> {}
extend DerivedFixed <: Value {}

// The extension's bound must reach Base<T> through both generic parent types.
open class Middle<T> <: Base<T> {}
class GenericDerived<T> <: Middle<T> {}
extend<T> GenericDerived<T> <: Value where T <: Marker {}

func read(value: Value): Int64 { value.value() }
func readDefault(value: DefaultValue): Int64 { value.value() }

main(): Int64 {
    read(Derived())
    readDefault(DerivedDefault())
    read(DerivedFixed())
    read(GenericDerived<Good>())
    return 0
}
