// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Check the closed interface instance when both inherited overloads are in the generic parent.

// EXEC: %compiler %cmp_opt --output-type=staticlib %n.cj -o %output 2>&1 | compare %f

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

func read(x: I<String>): Int64 {
    x.f("")
}

main() {}

// ASSERT: scan-1 error: global/static variable 'late' is used before initialization during initializing 'early'
// ASSERT: scan-1 1 error generated
