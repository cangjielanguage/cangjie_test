// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC-PIPE-0: %run %run_opt %output | compare %f
// ASSERT: scan-1 ACAC

class Entries<K, V> {
    init(_: Collection<(K, V)>) { print("C") }
    init(_: Array<(K, V)>) { print("A") }
}

main() {
    let pairs: Array<(Int64, Int64)> = [(1, 2)]
    let collection: Collection<(Int64, Int64)> = pairs
    let _ = Entries<Int64, Int64>(pairs)
    let _ = Entries<Int64, Int64>(collection)
    let _: Entries<Int64, Int64> = Entries(pairs)
    let _: Entries<Int64, Int64> = Entries(collection)
}
