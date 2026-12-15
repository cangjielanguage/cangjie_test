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

func useRes<T>(x: T): Unit where T <: Resource {
    try (r = x) {
        println("body")
    }
}

main() {
    useRes(U())
    0
}

/* SCAN
error: unsafe function 'close' cannot override or implement non-unsafe function 'close'
  ==> try_with_resource_generic_unsafe_close.cj:13:5:
   | 
13 |     public unsafe func close(): Unit {
   |     ^ 
   | 

1 error generated, 1 error printed.
*/
