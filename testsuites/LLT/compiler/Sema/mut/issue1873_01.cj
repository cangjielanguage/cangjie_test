// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface I1 {
    mut func f(): Unit
}

interface I2 {
    func f(): Unit
}

struct S1 <: I1 & I2 {
    public func f(): Unit {}
}

struct S2 <: I1 & I2 {
    public mut func f(): Unit {}
}

main(): Int64 { 0 }

// ASSERT: scan-1 error: 'mut' modifier of 'f' is incompatible with that in interface 'I1'
// ASSERT: scan-1 issue1873_01.cj:18:5:
// ASSERT: scan-1 error: 'mut' modifier of 'f' is incompatible with that in interface 'I2'
// ASSERT: scan-1 issue1873_01.cj:22:5:
// ASSERT: scan-1 2 errors generated
