// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %diag_json --error-count-limit=all %f -o %output

struct S1 {
    let x: ((S2, Int64), Int64)
    init(y: S2) { x = ((y, 0), 0) }
}

struct S2 {
    let y: S1
    init(z: S1) { y = z }
}

struct G<T> {
    let v: T
    init(w: T) { v = w }
}

struct Direct {
    let x: G<Direct>
    init(w: G<Direct>) { x = w }
}

struct Bad {
    let w: G<Bad>
    init(w: G<Bad>) { this.w = w }
}

func seed(): Bad { Bad(G<Bad>(seed())) }

struct Wrapped {
    Wrapped(let x: ((G<((Wrapped))>))) {}
}

type Cell<T> = (G<(T)>)
type Link = Cell<Aliased>

struct Aliased {
    Aliased(let x: Link) {}
}

struct Outer<T> {
    Outer(let v: Cell<((Int64, (T)))>) {}
}

struct Nested {
    Nested(let x: Outer<Nested>) {}
}

type PairAlias = ((Int64, (Second)))

struct First {
    First(let x: ((PairAlias, Bool))) {}
}

struct Second {
    Second(let x: (First)) {}
}

main(): Int64 {
    seed()
    0
}

// ASSERT: scan-7 sema_value_type_recursive
// ASSERT: scan 'S1->S2->S1'
// ASSERT: scan 'Direct->G->Direct'
// ASSERT: scan 'Bad->G->Bad'
// ASSERT: scan 'Wrapped->G->Wrapped'
// ASSERT: scan 'Aliased->G->Aliased'
// ASSERT: scan 'Nested->Outer->Nested'
// ASSERT: scan 'First->Second->First'
