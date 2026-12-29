// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface I<T> {}
open class Base<T, U> <: I<T> & I<U> {}
open class Middle<X, Y> <: Base<Y, Array<X>> {}
class Leaf<V> <: Middle<V, Array<Int64>> {}
func use(x: Leaf<Int64>) {}
main() {}

// ASSERT: scan-1 error: class 'Base' inherits or implements duplicate interface 'I'
// ASSERT: scan-1 superclass_duplicate_transitive.cj:13:13:
