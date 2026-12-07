// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output

struct S<T, U> {
    init() {}
}

extend<A, B> S<?B, A> <: Copyable {}

main() {
    let matching: S<?String, Int64> @local? = S<?String, Int64>()
    let copied: S<?String, Int64> @local! = matching
}
