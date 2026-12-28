// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../../CHIROpt/pick_defination.py
// EXEC: %compiler %cmp_opt -O0 %enableDevirtualization %dumpCHIRDebug -Woff all %f -o unoptimized
// EXEC: %python pick_defination.py unoptimized_CHIR/[0-9]*_CreateVTable.chirtxt "extend<[^\n]* @_CN7default1AIG_E<[^\n]*> <: Class-_CN7default2I1E \{" --regex > %n.unoptimized.extends
// EXEC: %python pick_defination.py unoptimized_CHIR/[0-9]*_CreateVTable.chirtxt "extend<[^\n]* @_CN7default1AIG_E<[^\n]*> <: Class-_CN7default2I2E \{" --regex >> %n.unoptimized.extends
// EXEC: compare %f < %n.unoptimized.extends
// EXEC: %compiler %cmp_opt %enableO2 %disableFuncInlining %enableDevirtualization %dumpCHIRDebug -Woff all %f -o optimized
// EXEC: %python pick_defination.py optimized_CHIR/[0-9]*_CreateVTable.chirtxt "extend<[^\n]* @_CN7default1AIG_E<[^\n]*> <: Class-_CN7default2I1E \{" --regex > %n.optimized.extends
// EXEC: %python pick_defination.py optimized_CHIR/[0-9]*_CreateVTable.chirtxt "extend<[^\n]* @_CN7default1AIG_E<[^\n]*> <: Class-_CN7default2I2E \{" --regex >> %n.optimized.extends
// EXEC: compare %f < %n.optimized.extends
// ASSERT: regex-2 extend<[^\n]* @_CN7default1AIG_E<[^\n]*> <: Class-_CN7default2I[12]E \{
// ASSERT: regex-begin extend<[^\n]* @_CN7default1AIG_E<[^\n]*> <: Class-_CN7default2I1E \{(?![^\n]*Class-_CN7default6MarkerE)
// ASSERT: scan-next vtable {
// ASSERT: scan-next Class-_CN7default2I1E {
// ASSERT: scan-next @f(Class-_CN7default2I1E&) -> Unit => @_CN7default2I11fHv
// ASSERT: regex-begin extend<[^\n]* @_CN7default1AIG_E<[^\n]*> <: Class-_CN7default2I2E \{[^\n]*Class-_CN7default6MarkerE
// ASSERT: scan-next vtable {
// ASSERT: scan-next Class-_CN7default2I1E {
// ASSERT: scan-next @f(Class-_CN7default2I1E&) -> Unit => @_CN7default2I21fHv

interface Marker {}
class Good <: Marker {}
class Bad {}

interface I1 {
    func f(): Int64 { 10 }
}

interface I2 <: I1 {
    func f(): Int64 { 20 }
}

class A<T> {}

// Keep the I1 path for every A<T>. The conditional I2 path must preserve its
// override independently, rather than copying I1.f from its sibling extension.
extend<T> A<T> <: I1 {}
extend<T> A<T> <: I2 where T <: Marker {}

func readI1(value: I1): Int64 { value.f() }
func readI2(value: I2): Int64 { value.f() }

main(): Int64 {
    readI1(A<Bad>())
    readI1(A<Good>())
    readI2(A<Good>())
    return 0
}
