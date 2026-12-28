// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../../CHIROpt/pick_defination.py
// EXEC: %compiler %cmp_opt %dumpCHIRDebug %f -o unoptimized
// EXEC: %python pick_defination.py unoptimized_CHIR/[0-9]*_CreateVTable.chirtxt "extend @_CN7default3SubE <: Class-_CN7default2I2E" | compare %f
// RUN-EXEC: %run %run_opt unoptimized
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %f -o optimized
// EXEC: %python pick_defination.py optimized_CHIR/[0-9]*_CreateVTable.chirtxt "extend @_CN7default3SubE <: Class-_CN7default2I2E" | compare %f
// RUN-EXEC: %run %run_opt optimized
// EXEC: %compiler %cmp_opt %enableO2 %disableDevirtualization %disableFuncInlining %f -o dynamic
// RUN-EXEC: %run %run_opt dynamic
// ASSERT: scan Class-_CN7default2I2E {
// ASSERT: regex @foo\([^\n]*=> @_CV?N7default2I03fooHv
// ASSERT: scan-not => @_CN7default2I23fooHv

// Issue #2209: the default belongs to I0, not to the empty extension of B.
interface I0 {
    func foo(): Int64 { 42 }
}
interface I2 {
    func foo(): Int64
}
open class B {}
extend B <: I0 {}
class Sub <: B {}
extend Sub <: I2 {}

// A specialized extension can contribute the same inherited default.
open class Fixed<T> {}
extend Fixed<Int64> <: I0 {}
class FixedSub <: Fixed<Int64> {}
extend FixedSub <: I2 {}

// Keep the more specific default while traversing the shared ancestor of a diamond.
interface Left <: I0 {}
interface Right <: I0 {}
interface Diamond <: Left & Right {
    func foo(): Int64 { 84 }
}
open class DiamondBase {}
extend DiamondBase <: Diamond {}
class DiamondSub <: DiamondBase {}
extend DiamondSub <: I2 {}

// Defaults from extensions must not replace an explicitly declared virtual method.
open class OwnBase {
    public open func foo(): Int64 { 79 }
}
extend OwnBase <: I0 {}
class OwnSub <: OwnBase {}
extend OwnSub <: I2 {}

// Preserve the instantiation of defaults introduced by a conditional, nested extension.
interface Marker {}
class Good <: Marker {
    public let value: Int64 = 73
}
interface GenericDefault<T> {
    func echo(value: T): T { value }
}
interface GenericRequired<T> {
    func echo(value: T): T
}
open class GenericBase<T> {}
extend<X> GenericBase<Option<X>> <: GenericDefault<X> where X <: Marker {}
class GenericSub<T> <: GenericBase<Option<T>> {}
extend<T> GenericSub<T> <: GenericRequired<T> where T <: Marker {}

func callI2(value: I2): Int64 { value.foo() }
func callOwn(value: OwnBase): Int64 { value.foo() }
func callGeneric(value: GenericRequired<Good>, input: Good): Good { value.echo(input) }

main(): Int64 {
    let result = callI2(Sub())
    if (result != 42) { return 1 }
    if (callI2(FixedSub()) != 42) { return 2 }
    if (callI2(DiamondSub()) != 84) { return 3 }
    if (callGeneric(GenericSub<Good>(), Good()).value != 73) { return 4 }
    if (callOwn(OwnSub()) != 79 || callI2(OwnSub()) != 79) { return 5 }
    println(result)
    return 0
}
