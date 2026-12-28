// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan 5

func count(n: Int64): Int64 {
    if (n == 0) { return 0 }
    count(n - 1) + 1
}

class C {
    static func make(): C { C(0) }
    let value = count(5)
    let build: () -> C = make

    init() {
        let _ = make()
    }

    init(_: Int64) {}
}

main() {
    println(C().value)
}
