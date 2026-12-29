// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// A concrete open receiver and its subclass share one inherited implementation.
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableDevirtualization %disableFuncInlining %dumpCHIRDebug -Woff all %f
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN7default4callHCNY_8OpenBaseE" | compare %f
// ASSERT: scan Apply(Class-_CN7default8OpenBaseE&->@_CN7default8OpenBase3fooHv
// ASSERT: scan-not Invoke(Class-_CN7default8OpenBaseE&->@_CN7default8OpenBase3fooHv

public open class OpenBase {
    public open func foo(): Int64 { 2 }
}

public class OnlyImpl <: OpenBase {}

func call(value: OpenBase): Int64 { value.foo() }

main(): Int64 { call(OnlyImpl()) - 2 }
