// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface I1 {
    prop value: Int64 { get() { 10 } }
}
interface I2 {
    prop value: Int64 { get() { 20 } }
}
interface I3 {
    prop value: Int64
}

class Missing <: I1 & I2 & I3 {}
main() {}

// ASSERT: scan-1 error: interface property 'value: Int64' must be implemented in 'Missing'
