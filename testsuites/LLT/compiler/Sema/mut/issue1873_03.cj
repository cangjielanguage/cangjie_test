// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

// Reverse the inheritance order and merge through an intermediate interface.
interface I1<T> {
    mut func f(_: T): Unit
}

interface I2 {
    func f(_: Int64): Unit
}

interface Combined <: I2 & I1<Int64> {}

struct S1 <: Combined {
    public func f(_: Int64): Unit {}
}

struct S2 <: Combined {
    public mut func f(_: Int64): Unit {}
}

main(): Int64 { 0 }

// ASSERT: scan-1 error: 'mut' modifier of 'f' is incompatible with that in interface 'I1'
// ASSERT: scan-1 error: 'mut' modifier of 'f' is incompatible with that in interface 'I2'
// ASSERT: scan-1 2 errors generated
