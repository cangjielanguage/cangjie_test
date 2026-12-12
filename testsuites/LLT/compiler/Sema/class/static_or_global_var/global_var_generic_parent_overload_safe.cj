// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Check the safe overload through I<Tag> with a generic parent providing both overloads.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

let early = read(C<Tag>())
let late = 42

interface I<T> {
    func f(x: T): Int64
}

class Tag {}

open class A<T> where T <: Tag {
    public func f(x: T): Int64 {
        1
    }
    public func f(x: String): Int64 {
        late
    }
}

class C<T> <: A<T> & I<T> & I<String> where T <: Tag {}

func read(x: I<Tag>): Int64 {
    x.f(Tag())
}

main() {
    println(early)
}

/* SCAN
1
*/
