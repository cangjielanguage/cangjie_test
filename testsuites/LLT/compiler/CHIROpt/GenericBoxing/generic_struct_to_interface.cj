// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableFuncInlining %dumpCHIRDebug -Woff unused --output-type=staticlib %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_FunctionInline.chirtxt" "Func @_CN7default5checkIG_" | compare %f
// EXEC: %compiler %cmp_opt %enableFuncInlining -Woff unused %f -o %output
// RUN-EXEC: %run %output
// ASSERT: scan Class-_CNat8ToStringE& = Box(
// ASSERT: scan-not CastToConcrete(

public struct S<T> <: ToString {
    public S(let value: Int64) {}
    public func toString(): String { "S${value}" }
}

public func show<R>(value: R): String where R <: ToString {
    let view: ToString = value
    view.toString()
}

public func check<T>(value: S<T>): String {
    show(value)
}

main(): Int64 {
    if (check(S<Int64>(42)) != "S42" || check(S<String>(7)) != "S7") {
        return 1
    }
    return 0
}
