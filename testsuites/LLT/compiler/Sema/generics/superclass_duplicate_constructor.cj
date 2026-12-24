// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface I<T> {}

open class C3<T> <: I<T> & I<Int64> {}

open class D<U> <: C3<U> {}

main(): Int64 {
    let _ = D<Int64>()
    0
}

// ASSERT: scan-1 error: class 'C3' inherits or implements duplicate interface 'I'
// ASSERT: scan-1 superclass_duplicate_constructor.cj:16:13:
