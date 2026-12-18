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

public enum E<T> {
    Value(T) | Empty
}

public func pass<R>(value: R, consume: (Any) -> Unit): Unit {
    consume(value)
}

public func check<T>(value: E<T>, consume: (Any) -> Unit): Unit {
    pass(value, consume)
}

main(): Int64 {
    check(E<Int64>.Value(42), { boxed: Any =>
        match ((boxed as E<Int64>).getOrThrow()) {
            case Value(value) => if (value != 42) { throw Exception("enum payload changed") }
            case Empty => throw Exception("enum constructor changed")
        }
    })
    check(E<String>.Empty, { boxed: Any =>
        match ((boxed as E<String>).getOrThrow()) {
            case Value(_) => throw Exception("empty enum constructor changed")
            case Empty => ()
        }
    })
    return 0
}
