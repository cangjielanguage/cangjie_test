// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output

interface Tag<T> {}
struct S<T, U> {}
type Nested<T> = ?T

extend<A, B> S<?B, A> <: Copyable & Tag<B> {}

main() {
    let value: S<Nested<String>, Int64> = S<Nested<String>, Int64>()
    let tagged: Tag<String> = value
    let local: S<Nested<String>, Int64> @local? = value
    let copied: S<?String, Int64> @local! = local
}
