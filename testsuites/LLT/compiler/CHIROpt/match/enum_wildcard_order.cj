// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -Woff unused %enableO2 %n.cj -o %output
// EXEC-PIPE-0: %run %output

enum E { A(Int64) | B(Int64, Int64) }
enum G<T> { A(T) }
func first(e: E): Int64 {
    match (e) {
        case A(_) => 10
        case A(0) => 20
        case B(1, 2) => 30
        case B(_, 3) => 40
        case B(1, 3) => 50
        case B(_, _) => 60
    }
}
func generic(e: G<Int64>): Int64 {
    match (e) {
        case A(_) => 1
        case A(2) => 2
    }
}
main(): Int64 {
    if (first(E.A(0)) != 10 || first(E.A(7)) != 10) { return 1 }
    if (first(E.B(1, 2)) != 30 || first(E.B(1, 3)) != 40 || first(E.B(4, 5)) != 60) { return 2 }
    if (generic(G<Int64>.A(2)) != 1) { return 3 }
    return 0
}
