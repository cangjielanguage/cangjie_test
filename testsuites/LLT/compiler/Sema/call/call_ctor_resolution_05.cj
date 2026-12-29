// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output
// ASSERT: scan-1 error: mismatched types
// ASSERT: scan-not ambiguous
// ASSERT: scan-1 1 error generated

class Entries<K, V> {
    init(_: Collection<(K, V)>) { print("C") }
    init(_: Array<(K, V)>) { print("A") }
}

main() {
    // Neither overload can change the fixed value type to String.
    let pairs: Array<(Int64, String)> = [(1, "a")]
    let _ = Entries<Int64, Int64>(pairs)
}
