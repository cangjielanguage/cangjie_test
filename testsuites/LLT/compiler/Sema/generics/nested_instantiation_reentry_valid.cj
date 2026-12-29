// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

interface Marker {}
class Seed <: Marker {}
class Wrapper<T> {}
class G<T> {
    func f(_: T): Int64 { 1 }
    func f(_: Wrapper<Seed>): Int64 { 2 }
}

class H<T> {}
extend<U> H<U> where U <: Marker {
    func m(a: G<U>): G<U> { a }
    func next(): H<Wrapper<U>> { H<Wrapper<U>>() }
}

extend<U> H<U> {
    func grow(): H<Array<U>> { H<Array<U>>() }
}

main() {
    // Wrapper<Seed> does not implement Marker, so the conflicting m signature is unavailable.
    let _ = H<Seed>().next()
    // Only expand the concrete uses, even though grow can generate arbitrarily deep types.
    let _ = H<Seed>().grow().grow()
}
