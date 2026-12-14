// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A function returning an Option of Unit with an implicit Unit return, whose return node is added after type
// checking: the empty body and the body ending with a declaration. The returned Option stays valid after the
// caller allocates other local values.

// LEVEL: 0
// EXEC: %compiler %local %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output

func emptyBody(): ?Unit @local! {}

func declarationTail(): ?Unit @local! {
    let value = 1
}

func halfEmpty(): ?Unit @local? {}

func halfTail(): ?Unit @local? {
    let value = 1
}

func nestedEmpty(): ??Unit @local! {}

func tryTail(): ?Unit @local! {
    try {
        let value = 1
    } finally {}
}

func loopTail(): ?Unit @local! {
    for (i in 0..3) {}
}

func check(round: Int64): Int64 {
    let a = emptyBody()
    let b = declarationTail()
    let c = halfEmpty()
    let d = halfTail()
    let e = nestedEmpty()
    let f = tryTail()
    let g = loopTail()
    let n1: ?Int64 @local! = None
    let n2: ?Int64 @local! = None
    let n3: ?Int64 @local! = None
    var bad = 0
    if (!a.isSome()) { bad++ }
    if (!b.isSome()) { bad++ }
    if (!c.isSome()) { bad++ }
    if (!d.isSome()) { bad++ }
    if (!e.isSome()) { bad++ }
    if (!f.isSome()) { bad++ }
    if (!g.isSome()) { bad++ }
    if (n1.isSome() || n2.isSome() || n3.isSome()) { bad++ }
    bad
}

main(): Int64 {
    var bad = 0
    for (i in 0..64) { bad += check(i) }
    if (bad != 0) { return 1 }
    0
}
