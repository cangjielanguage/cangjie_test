// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// An extension member reused as an interface implementation must be followed through another extension.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 | compare %f

let early = read(A())
let late = 42

interface I {
    func f(): Int64
}

class A {}

extend A {
    public func f(): Int64 {
        late
    }
}

extend A <: I {}

func read(x: I): Int64 {
    x.f()
}

main() {}

// ASSERT: scan-1 error: global/static variable 'late' is used before initialization during initializing 'early'
// ASSERT: scan-1 1 error generated
