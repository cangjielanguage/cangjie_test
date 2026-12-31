// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

struct Link<T> {
    let next: Chain<T>
    let tag: Int64

    init(next: Chain<T>, tag: Int64) {
        this.next = next
        this.tag = tag
    }
}

enum Chain<T> {
    | End
    | Cons(Link<T>, T)
    | Append(T, Link<T>)
}

// Only the recursive field is boxed, regardless of its position next to a generic field.
func check(chain: Chain<Int64>): Bool {
    match (chain) {
        case Cons(link, value) => link.tag == 17 && value == 29
        case Append(value, link) => link.tag == 17 && value == 29
        case End => false
    }
}

main(): Int64 {
    let link = Link<Int64>(Chain<Int64>.End, 17)
    if (!check(Chain<Int64>.Cons(link, 29))) { return 1 }
    if (!check(Chain<Int64>.Append(29, link))) { return 2 }
    return 0
}
