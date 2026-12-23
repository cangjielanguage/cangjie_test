// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output

struct Box<T> {
    Box(let value: T) {}
}

struct Select<T, U> {
    Select(let value: U) {}
}

type Cell<T> = ((Box<(T)>))

enum End<T> {
    Stop | Next(T)
}

class Ref<T> {
    Ref(let value: T) {}
}

interface View<T> {
    func read(): T
}

struct Finite {
    Finite(let a: Select<Finite, Int64>, let b: Cell<Array<Finite>>, let c: Box<() -> Finite>,
        let d: Box<End<Finite>>, let e: Box<Ref<Finite>>, let f: Box<View<Finite>>) {}
}

main(): Int64 {
    let x = Box(Box(42))
    return x.value.value - 42
}
