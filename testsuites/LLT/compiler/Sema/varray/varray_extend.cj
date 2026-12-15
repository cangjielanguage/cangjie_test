// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: varray_extend.pkg.cj
// EXEC: %compiler %cmp_opt %f varray_extend.pkg.cj -o %output
// EXEC: %run %run_opt %output %run_args | compare %f
// ASSERT: scan 42
// ASSERT: scan 24
// ASSERT: scan 3
// ASSERT: scan 64

package varray_extension

main(): Int64 {
    let v = VArray<Int64, $3>(repeat: 0)
    println(v.foo())
    let other = VArray<Int64, $2>(repeat: 0)
    println(other.foo())
    println(v.size)
    let unsigned = VArray<UInt64, $2>(repeat: 0)
    println(unsigned.unsignedOnly())
    0
}
