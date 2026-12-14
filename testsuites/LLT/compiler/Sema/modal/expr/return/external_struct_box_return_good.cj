// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output

interface I {}
struct S <: I {
    exclave init(this @local!) {}
}
class C <: I {
    init(this @local!) {
        exclave {}
    }
}

func classReturn(value: C @local!): I @local! { value }
func same(value: S @local!): S @local! { value }
func boxed(value: S @local!): I @local! { exclave { value } }

main(): Int64 {
    let s: S @local! = S()
    let c: C @local! = C()
    let a = classReturn(c)
    let b = same(s)
    let d = boxed(s)
    0
}
