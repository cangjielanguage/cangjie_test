// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %local %cmp_opt %enableFuncInlining %dumpCHIRDebug -Woff unused --output-type=staticlib %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_FunctionInline.chirtxt" "Func @_CN7default5checkIG_" | compare %f
// EXEC: %compiler %local %cmp_opt %enableFuncInlining -Woff unused %f -o %output
// RUN-EXEC: %run %output
// ASSERT: scan-1 StartRegion()
// ASSERT: scan-1 EndRegion()
// ASSERT: scan Class-_CN7default1IE @local!& = Box(
// ASSERT: scan-not CastToConcrete(

// A Copyable source still needs a local box when the target interface is local!.
// Neither the parameter nor the Bool return can independently reserve a region.
public interface I {}

public struct S<T> <: Copyable & I {
    public S(let value: Int64) {}
}

public func probe<R>(value: R): Bool where R <: I & Copyable {
    let viewed: I @local! = value
    viewed is R
}

public func check<T>(value: S<T>): Bool {
    probe(value)
}

main(): Int64 {
    for (_ in 0..64) {
        let number = S<Int64>(42)
        let text = S<String>(7)
        if (!check(number) || !check(text) || number.value != 42 || text.value != 7) {
            return 1
        }
    }
    return 0
}
