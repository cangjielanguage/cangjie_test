// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableO2 %enableDevirtualization %disableFuncInlining %dumpCHIRDebug -Woff unused %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_Devirtualization.chirtxt" "Func @_CIN7default9Converter7convert" | compare %f
// RUN-EXEC: %run main
// ASSERT: scan Class-_CNat3AnyE& = Box(
// ASSERT: scan-not CastToConcrete(
// ASSERT: scan-not Generic-

// Devirtualization instantiates Converter.convert<R> with S<String> while inlining is disabled.
interface Convert {
    func convert<R>(value: R): Any
}

class Converter <: Convert {
    public func convert<R>(value: R): Any { value }
}

struct S<T> {
    public S(let value: Int64) {}
}

main(): Int64 {
    let converter: Convert = Converter()
    let value = (converter.convert(S<String>(42)) as S<String>).getOrThrow()
    if (value.value != 42) { return 1 }
    return 0
}
