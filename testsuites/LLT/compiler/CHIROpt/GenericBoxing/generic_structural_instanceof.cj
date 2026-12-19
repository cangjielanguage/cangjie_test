// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O1 %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -Os %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -Oz %f -o %output
// RUN-EXEC: %run %output

open class Base {}
class Sub <: Base {
    public let tag: Int64 = 77
}

func tupleIs<T>(value: T): Bool {
    value is (Sub, Int64)
}
func tupleMatch<T>(value: T): Bool {
    match (value) {
        case _: (Sub, Int64) => true
        case _ => false
    }
}
func tupleAs<T>(value: T): Int64 {
    if (let Some(pair) <- (value as (Sub, Int64))) {
        return pair[0].tag + pair[1]
    }
    return -1
}
func nestedTupleIs<T>(value: T): Bool {
    value is ((Sub, Int64), Sub)
}
func functionIs<T>(value: T): Bool {
    value is () -> Sub
}
func functionMatch<T>(value: T): Bool {
    match (value) {
        case _: () -> Sub => true
        case _ => false
    }
}
func functionAs<T>(value: T): Int64 {
    if (let Some(fn) <- (value as () -> Sub)) {
        return fn().tag
    }
    return -1
}
func specific(): () -> Sub { { => Sub() } }
func general(): () -> Base { { => Base() } }

main(): Int64 {
    let tuple: (Base, Int64) = (Sub(), 1)
    let wrongTuple: (Base, Int64) = (Base(), 1)
    if (!tupleIs(tuple) || !tupleMatch(tuple) || tupleAs(tuple) != 78 ||
        tupleIs(wrongTuple) || tupleMatch(wrongTuple) || tupleAs(wrongTuple) != -1) {
        return 1
    }
    let nested: ((Base, Int64), Base) = ((Sub(), 42), Sub())
    let wrongNested: ((Base, Int64), Base) = ((Sub(), 42), Base())
    if (!nestedTupleIs(nested) || nestedTupleIs(wrongNested)) {
        return 2
    }
    let fn: () -> Base = specific()
    let wrongFn: () -> Base = general()
    if (!functionIs(fn) || !functionMatch(fn) || functionAs(fn) != 77 ||
        functionIs(wrongFn) || functionMatch(wrongFn) || functionAs(wrongFn) != -1) {
        return 3
    }
    return 0
}
