// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan-1 causes ambiguous function 'f'
// ASSERT: scan-1 1 error generated

interface Marker {}
class Seed <: Marker {}
class Wrapper<T> {}
extend Wrapper<Seed> <: Marker {}

class G<T> {
    func f(_: T): Int64 { 1 }
    func f(_: Wrapper<Seed>): Int64 { 2 }
}

class H<T> {}
extend<U> H<U> where U <: Marker {
    func m(a: G<U>): G<U> { a }
    func next(): H<Wrapper<U>> { H<Wrapper<U>>() }
}

// The explicit instance satisfies Marker. Check m without recursively expanding next.
main() {
    let _ = H<Wrapper<Seed>>()
}
