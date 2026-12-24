// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface I1<T> {}
open class C3<T> <: I1<T> & I1<Int32> {}
class C4<T> <: C3<T> {}
main(): Int64 {
    let _: C4<Int32> = C4<Int32>()
    0
}

// ASSERT: scan-2 error: class 'C3' inherits or implements duplicate interface 'I1'
// ASSERT: scan-1 superclass_duplicate_annotation.cj:13:12:
// ASSERT: scan-1 superclass_duplicate_annotation.cj:13:24:
