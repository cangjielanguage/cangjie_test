// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableFuncInlining %dumpCHIRDebug -Woff unused --output-type=staticlib %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_FunctionInline.chirtxt" "Func @_CN7default5checkIG_" | compare %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_FunctionInline.chirtxt" "Func @_CN7default10unresolvedIG_" | compare %f
// EXEC: %compiler %cmp_opt %enableFuncInlining -Woff unused %f -o %output
// RUN-EXEC: %run %output
// ASSERT: scan CastToConcrete(
// ASSERT: scan-not Box(

// A class and an unresolved type parameter must keep their generic conversion.
public class C<T> {
    public C(let value: T) {}
}

public func pass<R>(value: R, consume: (Any) -> Unit): Unit {
    consume(value)
}

public func check<T>(value: C<T>, consume: (Any) -> Unit): Unit {
    pass(value, consume)
}

public func unresolved<T>(value: T, consume: (Any) -> Unit): Unit {
    pass(value, consume)
}

main(): Int64 {
    let value = C<Int64>(42)
    check(value, { boxed: Any =>
        if (!refEq((boxed as C<Int64>).getOrThrow(), value)) {
            throw Exception("generic class identity changed")
        }
    })
    unresolved(42, { boxed: Any =>
        if ((boxed as Int64).getOrThrow() != 42) {
            throw Exception("unresolved generic payload changed")
        }
    })
    return 0
}
