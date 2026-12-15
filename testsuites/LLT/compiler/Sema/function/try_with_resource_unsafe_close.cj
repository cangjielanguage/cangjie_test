// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

class U <: Resource {
    public func isClosed(): Bool {
        false
    }
    public unsafe func close(): Unit {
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
  ==> try_with_resource_unsafe_close.cj:19:5:
   | 
19 |     try (r = U()) {
   |     ^ 
   | 

error: unsafe or native function 'close' cannot override or implement non-unsafe function 'close'
  ==> try_with_resource_unsafe_close.cj:13:5:
   | 
13 |     public unsafe func close(): Unit {
   |     ^ 
   | 

2 errors generated, 2 errors printed.
*/
