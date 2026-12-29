// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %disableDevirtualization -Woff all %f -o %n.reference
// RUN-EXEC: %run %run_opt %n.reference > %n.reference.txt
// EXEC: %compiler %cmp_opt %enableDevirtualization %dumpCHIRDebug -Woff all %f
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN7default3useHv" | compare %f
// RUN-EXEC: %run %run_opt main > %n.actual.txt
// RUN-EXEC: %python -c "assert open('%n.reference.txt').read() == open('%n.actual.txt').read()"
// EXEC: %compiler %cmp_opt %enableO2 %disableFuncInlining %enableDevirtualization %dumpCHIRDebug -Woff all %f -o optimized
// EXEC: %python pick_defination.py optimized_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN7default3useHv" | compare %f
// RUN-EXEC: %run %run_opt optimized > %n.o2.txt
// RUN-EXEC: %python -c "assert open('%n.reference.txt').read() == open('%n.o2.txt').read()"
// ASSERT: scan Invoke(Class-_CN7default5ValueE&->@_CN7default5Value4readHv
// ASSERT: scan-not Apply(Class-_CN7default9ContainerIG_E<Class-_CN7default4BothE&>&->@_CN7default5Value4readHv
// ASSERT: scan-not Apply(Class-_CN7default9ContainerIG_E<Class-_CN7default4BothE&>&->@_CN7default7Derived4readHv

// Neither marker bound implies the other, so the two extensions keep different
// Value.read implementations. Both bounds hold for Container<Both>; selecting
// the first matching vtable would incorrectly commit to just one implementation.
interface LeftMarker {}
interface RightMarker {}
class Both <: LeftMarker & RightMarker {}
interface Value { func read(): Int64 { 19 } }
interface Derived <: Value { func read(): Int64 { 31 } }
class Container<T> {}
extend<T> Container<T> <: Value where T <: LeftMarker {}
extend<T> Container<T> <: Derived where T <: RightMarker {}

func use(): Int64 {
    let value: Value = Container<Both>()
    value.read()
}

main(): Int64 {
    println(use())
    return 0
}
