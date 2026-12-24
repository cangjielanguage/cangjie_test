// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface I<T> {}
open class Parent<T, U> <: I<U> {}
extend<T> Parent<T, Int64> <: I<T> {}
class Child<T> <: Parent<T, Int64> {}
main() {
    let _ = Child<Int64>()
}

// ASSERT: scan-1 error: class 'Parent' inherits or implements duplicate interface 'I'
// ASSERT: scan-1 superclass_duplicate_extension.cj:14:13:
