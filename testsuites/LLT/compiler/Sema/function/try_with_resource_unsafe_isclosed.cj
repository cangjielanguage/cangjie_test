// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

class U <: Resource {
    public unsafe func isClosed(): Bool {
        false
    }
    public func close(): Unit {
        println("U-CLOSE")
    }
}

main() {
    try (r = U()) {
        println("body")
    }
    0
}

/* SCAN
error: unsafe function or native function should be invoked in unsafe context.
  ==> try_with_resource_unsafe_isclosed.cj:19:5:
   | 
19 |     try (r = U()) {
   |     ^ 
   | 

error: unsafe or native function 'isClosed' cannot override or implement non-unsafe function 'isClosed'
  ==> try_with_resource_unsafe_isclosed.cj:10:5:
   | 
10 |     public unsafe func isClosed(): Bool {
   |     ^ 
   | 

2 errors generated, 2 errors printed.
*/
