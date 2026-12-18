// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %local %cmp_opt %enableO2 %enableDevirtualization %disableFuncInlining %dumpCHIRDebug -Woff unused %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_Devirtualization.chirtxt" "Func @_CIN7default9Converter5probe" | compare %f
// RUN-EXEC: %run main
// ASSERT: scan-1 StartRegion()
// ASSERT: scan-1 EndRegion()
// ASSERT: scan Class-_CN7default1IE @local?& = Box(
// ASSERT: scan-not CastToConcrete(
// ASSERT: scan-not Generic-

// The instantiated callee must own a region even when its generic parameter is
// converted to maybe-local in its body and its return type is Bool.
interface I {}

struct S<T> <: I {
    public S(let value: Int64) {}
}

interface Probe {
    func probe<R>(value: R): Bool where R <: I
}

class Converter <: Probe {
    public func probe<R>(value: R): Bool where R <: I {
        let localValue: R @local? = value
        let viewed: I @local? = localValue
        viewed is R
    }
}

main(): Int64 {
    let converter: Probe = Converter()
    for (_ in 0..64) {
        let value = S<String>(42)
        if (!converter.probe(value) || value.value != 42) { return 1 }
    }
    return 0
}
