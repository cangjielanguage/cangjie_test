// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface I<T> {}
interface J<T> <: I<T> & I<Int64> {}
open class Parent<T> <: J<T> {}
class Child<T, U> <: Parent<T> & J<U> {}
main() {
    let _ = Child<String, Int64>()
}

// ASSERT: scan-1 error: class 'Child' inherits or implements duplicate interface 'I'
// ASSERT: scan-1 superclass_duplicate_paths.cj:14:13:
