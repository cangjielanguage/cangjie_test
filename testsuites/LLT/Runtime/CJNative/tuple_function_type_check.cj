// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// EXEC: %compiler %cmp_opt %f %enableO2 -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan any tuple: true
// ASSERT: scan generic tuple: true
// ASSERT: scan tuple pattern: true

open class Base {}

class Derived <: Base {}

func isFunctionTuple<T>(value: T): Bool {
    value is ((Int64) -> Int64, Base)
}

main(): Unit {
    let tuple: ((Int64) -> Int64, Derived) = ({ x: Int64 => x }, Derived())
    let boxed: Any = tuple

    println("any tuple: ${boxed is ((Int64) -> Int64, Base)}")
    println("generic tuple: ${isFunctionTuple(tuple)}")
    let matched = match (boxed) {
        case _: ((Int64) -> Int64, Base) => true
        case _ => false
    }
    println("tuple pattern: ${matched}")
}
