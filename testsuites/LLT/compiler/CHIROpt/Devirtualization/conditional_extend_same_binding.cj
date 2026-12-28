// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableDevirtualization %dumpCHIRDebug -Woff all %f
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN7default3useHv" | compare %f
// RUN-EXEC: %run %run_opt main
// EXEC: %compiler %cmp_opt %enableO2 %disableFuncInlining %enableDevirtualization %dumpCHIRDebug -Woff all %f -o optimized
// EXEC: %python pick_defination.py optimized_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN7default3useHv" | compare %f
// RUN-EXEC: %run %run_opt optimized
// ASSERT: scan Apply(Class-_CN7default9ContainerIG_E<Class-_CN7default4GoodE&>&->@_CN7default5Value4readHv
// ASSERT: scan-not Invoke(Class-_CN7default5ValueE&->@_CN7default5Value4readHv

// Keep the unconditional Value path: the Derived extension does not apply to
// every Container<T>. For Container<Good>, both paths resolve to the same
// Value.read function and owner, so devirtualization must still succeed.
interface Marker {}
class Good <: Marker {}
interface Value { func read(): Int64 { 19 } }
interface Derived <: Value {}
class Container<T> {}
extend<T> Container<T> <: Value {}
extend<T> Container<T> <: Derived where T <: Marker {}

func use(): Int64 {
    let value: Value = Container<Good>()
    value.read()
}

main(): Int64 {
    if (use() != 19) { return 1 }
    return 0
}
