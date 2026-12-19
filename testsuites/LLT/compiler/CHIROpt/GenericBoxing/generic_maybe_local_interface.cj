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
// ASSERT: scan Class-_CN7default1IE @local?& = Box(
// ASSERT: scan-not CastToConcrete(

// The conversion is used by InstanceOf, without a local-returning method call that
// could independently reserve a region. The maybe-local case had no region before inlining.
public interface I {}

public struct S<T> <: I {
    public S(let value: Int64) {}
    public exclave init(this @local!, value: Int64) { this.value = value }
}

public func probe<R>(value: R @local?): Bool where R <: I {
    let viewed: I @local? = value
    viewed is R
}

public func check<T>(value: S<T> @local?): Bool {
    probe(value)
}

main(): Int64 {
    for (_ in 0..64) {
        let number: S<Int64> @local! = S<Int64>(42)
        let text: S<String> @local! = S<String>(7)
        if (!check(number) || !check(text) || number.value != 42 || text.value != 7) {
            return 1
        }
    }
    return 0
}
