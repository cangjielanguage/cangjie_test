// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// A grandchild override must be considered even when the direct child inherits.
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableDevirtualization --fno-chir-function-inlining %dumpCHIRDebug -Woff all %f
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN7default7inspect" | compare %f
// EXEC-PIPE-0: %run main
// EXEC: %compiler %cmp_opt -O2 -Woff all %f -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -O2 -g -Woff all %f -o %output
// EXEC-PIPE-0: %run %output
// ASSERT: scan Invoke(Class-_CN7default4BaseE&->@_CN7default4Base5valueHv
// ASSERT: scan-not Apply(

public open class Base {
    public open func value(): Int64 { 1 }
}

public open class Middle <: Base {}

public class Leaf <: Middle {
    public override func value(): Int64 { 2 }
}

func inspect(value: Base): Int64 {
    value.value()
}

main(): Int64 {
    if (inspect(Base()) != 1 || inspect(Middle()) != 1 || inspect(Leaf()) != 2) {
        return 1
    }
    return 0
}
