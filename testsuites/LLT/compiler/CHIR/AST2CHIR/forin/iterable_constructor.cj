// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan ctor=1;iterator;42;42;42;ctor=1;iterator;42;42;42;done

// Issue #1829: matching the Range constructor signature must not bypass user code.
class Fake <: Iterable<Int64> {
    let items: Array<Int64>

    init(a: Int64, b: Int64, c: Int64, d: Bool, e: Bool, f: Bool) {
        items = [42, 42, 42]
        if (a == 1 && b == 2 && !d && !e && f) {
            print("ctor=${c};")
        }
    }

    public func iterator(): Iterator<Int64> {
        print("iterator;")
        return items.iterator()
    }
}

main() {
    for (x in Fake(1, 2, 1, false, false, true)) {
        print("${x};")
    }
    for (x in Fake(1, 2, (1), false, false, true)) {
        print("${x};")
    }
    println("done")
}
