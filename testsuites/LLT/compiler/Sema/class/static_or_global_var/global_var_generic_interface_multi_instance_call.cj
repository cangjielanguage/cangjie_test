// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Calling through the matching generic interface instance must still include the member reading late.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 | compare %f

let early = read(C())
let late = 42

interface I<T> {
    func f(x: T): Int64
}

class C <: I<Int64> & I<String> {
    public func f(x: Int64): Int64 {
        late
    }
    public func f(x: String): Int64 {
        1
    }
}

func read(x: I<Int64>): Int64 {
    x.f(0)
}

main() {}

// ASSERT: scan-1 error: global/static variable 'late' is used before initialization during initializing 'early'
// ASSERT: scan-1 1 error generated
