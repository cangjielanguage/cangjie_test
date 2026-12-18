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
// ASSERT: scan Box(
// ASSERT: scan-not CastToConcrete(

// Inlining pass substitutes S<T> for R; its representation is already a value type.
public struct S<T> {
    public S(let value: Any) {}
}

public func pass<R>(value: R, consume: (Any) -> Unit): Unit {
    consume(value)
}

public func check<T>(value: S<T>, consume: (Any) -> Unit): Unit {
    pass(value, consume)
}

main(): Int64 {
    check(S<Int64>(42), { boxed: Any =>
        if (((boxed as S<Int64>).getOrThrow().value as Int64).getOrThrow() != 42) {
            throw Exception("generic struct payload changed")
        }
    })
    check(S<String>("payload"), { boxed: Any =>
        if (((boxed as S<String>).getOrThrow().value as String).getOrThrow() != "payload") {
            throw Exception("generic struct reference payload changed")
        }
    })
    return 0
}
