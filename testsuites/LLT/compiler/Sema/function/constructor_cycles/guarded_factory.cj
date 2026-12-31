// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan 42

class Entry {
    let value = lookup(false)
    init() {}
}

func lookup(create: Bool): Int64 {
    if (create) {
        Entry().value
    } else {
        42
    }
}

main() {
    println(Entry().value)
}
