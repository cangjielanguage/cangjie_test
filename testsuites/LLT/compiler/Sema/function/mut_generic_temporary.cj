// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

interface I {
    mut func inc(): Unit
}

struct V <: I {
    var x: Int64 = 0
    public mut func inc(): Unit { x++ }
}

func mk<T>(t: T): T { t }

func check<T>(t: T, arr: Array<T>): Unit where T <: I {
    mk(t).inc()
    arr[0].inc()
}

func checkBounds<T>(t: T): Unit where T <: I & Any {
    mk(t).inc()
}

main(): Int64 {
    check(V(), [V()])
    checkBounds(V())
    0
}

/* SCAN
error: cannot use mutable function on immutable value
  ==> mut_generic_temporary.cj:21:5:
   | 
21 |     mk(t).inc()
   |     ^^^^^ ~~~ is a mutable function
   |     |
   |     is immutable
   | 

error: cannot use mutable function on immutable value
  ==> mut_generic_temporary.cj:22:5:
   | 
22 |     arr[0].inc()
   |     ^^^^^^ ~~~ is a mutable function
   |     |
   |     is immutable
   | 

error: cannot use mutable function on immutable value
  ==> mut_generic_temporary.cj:26:5:
   | 
26 |     mk(t).inc()
   |     ^^^^^ ~~~ is a mutable function
   |     |
   |     is immutable
   | 

3 errors generated, 3 errors printed.
*/
