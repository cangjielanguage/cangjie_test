// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression: when a generic resource type has several upper bounds, try-with-resources must
// inspect the members resolved from every bound. An unsafe 'close' in a later bound must not be
// hidden by a non-unsafe 'close' found earlier, regardless of the bound order.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface UnsafeClose {
    unsafe func close(): Unit
}

func useResourceFirst<T>(x: T): Unit where T <: Resource & UnsafeClose {
    try (r = x) {
        println("body")
    }
}

func useUnsafeFirst<T>(x: T): Unit where T <: UnsafeClose & Resource {
    try (r = x) {
        println("body")
    }
}

main() {
    0
}

/* SCAN
error: unsafe function or native function should be invoked in unsafe context.
  ==> try_with_resource_multi_bound_unsafe_close.cj:18:5:
   | 
18 |     try (r = x) {
   |     ^ 
   | 

error: unsafe function or native function should be invoked in unsafe context.
  ==> try_with_resource_multi_bound_unsafe_close.cj:24:5:
   | 
24 |     try (r = x) {
   |     ^ 
   | 

2 errors generated, 2 errors printed.
*/
