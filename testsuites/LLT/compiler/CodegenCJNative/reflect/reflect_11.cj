// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan Some(98765) => 98765
// ASSERT: scan Option<(Int64, Int64)>.None => NoneValueException
// ASSERT: scan Option<(Int64, Object)>.None => NoneValueException

import std.reflect.*

main(): Int64 {
    let fnInt = EnumTypeInfo.of<Option<Int64>>().getInstanceFunction("getOrThrow", [])
    let some = (fnInt.apply(Option<Int64>.Some(98765), []) as Int64).getOrThrow()
    println("Some(98765) => ${some}")

    let fnTup = EnumTypeInfo.of<Option<(Int64, Int64)>>().getInstanceFunction("getOrThrow", [])
    try {
        // Only invoke apply: a failed 'as' cast would also surface as NoneValueException
        // via getOrThrow and could mask a wrongly returned value.
        fnTup.apply(Option<(Int64, Int64)>.None, [])
        println("Option<(Int64, Int64)>.None returned without exception")
        return 1
    } catch (e: NoneValueException) {
        println("Option<(Int64, Int64)>.None => NoneValueException")
    }

    let fnObj = EnumTypeInfo.of<Option<(Int64, Object)>>().getInstanceFunction("getOrThrow", [])
    try {
        fnObj.apply(Option<(Int64, Object)>.None, [])
        println("Option<(Int64, Object)>.None returned without exception")
        return 1
    } catch (e: NoneValueException) {
        println("Option<(Int64, Object)>.None => NoneValueException")
    }
    return 0
}
