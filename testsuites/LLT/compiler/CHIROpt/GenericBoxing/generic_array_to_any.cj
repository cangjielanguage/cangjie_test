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
// ASSERT: scan Class-_CNat3AnyE& = Box(
// ASSERT: scan-not CastToConcrete(

public func pass<R>(value: R): Any { value }

public func check<T>(value: Array<T>): Any { pass(value) }

main(): Int64 {
    let numbers = (check<Int64>([7, 42]) as Array<Int64>).getOrThrow()
    let strings = (check<String>(["payload"]) as Array<String>).getOrThrow()
    if (numbers.size != 2 || numbers[0] != 7 || numbers[1] != 42 ||
        strings.size != 1 || strings[0] != "payload") {
        return 1
    }
    return 0
}
