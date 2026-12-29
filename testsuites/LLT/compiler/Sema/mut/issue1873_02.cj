// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface I1 {
    mut func f(): Unit
}

interface I2 <: I1 {
    func f(): Unit
}

struct S <: I2 {
    public func f(): Unit {}
}

main(): Int64 {
    let i1: I1 = S()
    i1.f()
    return 0
}

// ASSERT: scan-1 error: 'mut' modifier of 'f' is incompatible with that in interface 'I1'
// ASSERT: scan-1 issue1873_02.cj:14:5:
// ASSERT: scan-1 1 error generated
