// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %n.%suffix
// EXEC-PIPE-0: %run %run_opt %n.%suffix | compare %f
// ASSERT: scan-3 init T
// ASSERT: scan-not init Base

open class Base {}

class Sub <: Base {}

class C<T> where T <: Base {
    init(_: T) {
        println("init T")
    }

    init(_: Base) {
        println("init Base")
    }
}

main() {
    // Explicit outer type argument: constructors are compared after T -> Sub.
    let _ = C<Sub>(Sub())
    // Outer type argument fixed by the expected type.
    let _: C<Sub> = C(Sub())
    // Automatic Option boxing preserves the expected constructor type.
    let _: ?C<Sub> = C(Sub())
    0
}
