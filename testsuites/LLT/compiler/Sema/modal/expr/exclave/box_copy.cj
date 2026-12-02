// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Inside exclave the external @local! elements become internal, so the literal is valid.

// EXEC: %compiler %local %f -o %output

func foo(): ?Int @local! {
    let a: Int64 @local! = 3
    return a
    let b: Int64 @local? = 4
    return b
    let c = 5
    return c
}
func foo2(): ?Int @local? {
    let a: Int64 @local! = 3
    return a
    let b: Int64 @local? = 4
    return b
    let c = 5
    return c
}
func foo3(): ?Int {
    let a: Int64 @local! = 3
    return a
    let b: Int64 @local? = 4
    return b
    let c = 5
    return c
}

func bar(): ?ToString @local! {
    let a: Int @local! = 3
    return a
    let b: Int @local? = 4
    return b
    let c = 5
    return c
}
func bar2(): ?ToString @local? {
    let a: Int @local! = 3
    return a
    let b: Int @local? = 4
    return b
    let c = 5
    return c
}
func bar3(): ?ToString {
    let a: Int @local! = 3
    return a
    let b: Int @local? = 4
    return b
    let c = 5
    return c
}

func baz(): ToString @local! {
    let a: Int @local! = 3
    return a
    let b: Int @local? = 4
    return b
    let c = 5
    return c
}
func baz2(): ToString @local? {
    let a: Int @local! = 3
    return a
    let b: Int @local? = 4
    return b
    let c = 5
    return c
}
func baz3(): ToString {
    let a: Int @local! = 3
    return a
    let b: Int @local? = 4
    return b
    let c = 5
    return c
}

main() {}