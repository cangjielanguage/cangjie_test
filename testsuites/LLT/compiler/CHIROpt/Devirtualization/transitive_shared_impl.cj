// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// Multiple receivers across a diamond and a deep chain share one implementation.
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableDevirtualization --fno-chir-function-inlining %dumpCHIRDebug -Woff all %f
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN7default7inspect" | compare %f
// EXEC-PIPE-0: %run main
// EXEC: %compiler %cmp_opt -O2 -Woff all %f -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -O2 -g -Woff all %f -o %output
// EXEC-PIPE-0: %run %output
// ASSERT: scan Apply(Class-_CN7default4BaseE&->@_CN7default4Base5valueHv
// ASSERT: scan-not Invoke(

public interface Root {
    func value(): Int64
}

public interface LeftView <: Root {}
public interface RightView <: Root {}

public open class Base <: LeftView & RightView {
    public open func value(): Int64 { 7 }
}

public open class Middle <: Base {}
public class Left <: Middle {}
public class Right <: Middle {}
public class Direct <: Base {}

func inspect(value: Root): Int64 {
    value.value()
}

main(): Int64 {
    if (inspect(Base()) != 7 || inspect(Middle()) != 7 || inspect(Left()) != 7 ||
        inspect(Right()) != 7 || inspect(Direct()) != 7) {
        return 1
    }
    return 0
}
