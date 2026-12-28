// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

import std.core
import std.core as renamed
import std.core.CFunc as Callback

type Handler = ((core.CFunc<(Id<Id<Signature>>)>))
type AnotherHandler = (Handler)
type Id<T> = T
type Signature = ((Unary<Int64>))
type Unary<T> = (T) -> T

let f: core.CFunc<(Int64) -> Unit> = { _ => () }

main(): Int64 {
    let a: core.CFunc<(CPointer<Int8>) -> Unit> = { _ => () }
    let b: CFunc<(CPointer<Int8>) -> Unit> = a
    let add: Handler = { x => x + 1 }
    let ptr = CPointer<Unit>(add)
    let direct: CFunc<(((Int64) -> Int64))> = add
    let first: renamed.CFunc<Signature> = Callback<((Signature))>(ptr)
    let second: Callback<Unary<Int64>> = core.CFunc<((Int64) -> Int64)>(ptr)
    let third = AnotherHandler(ptr)
    unsafe {
        b(CPointer<Int8>())
        f(0)
        return direct(first(second(third(0)))) - 4
    }
}
