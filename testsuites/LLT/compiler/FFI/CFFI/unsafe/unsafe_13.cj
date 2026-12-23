// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
// EXEC: %compiler %cmp_opt %f -o %output 2>&1 | compare %f

// Unsafe functions cannot be used as name references, the operands of `~>` included.

unsafe func f(x: Int32): Float32 { Float32(x) }
unsafe func g(x: Float32): Int32 { Int32(x) }

var fg = f ~> g  // error

let lambdaComp = { x: Int32 => x } ~> f // error

unsafe func h1<T>(x: T): T { x }
unsafe func h2<T>(x: T): T { x }
var hh = h1<Int32> ~> h2<Int32> // error

// COMPOSITION with operator `()` overloading
class A {
    public unsafe operator func ()(x: Int32): Int32 {
        x
    }
}

class B {
    public unsafe operator func ()(x: Float32): Float32 {
        x
    }
}

unsafe main() {
    let objA = A()
    let objB = B()
    let af = objA ~> f // error
    let fb = f ~> objB // error
    let aa = objA ~> objA // error
    println(af(1))
    println(fb(2))
    println(aa(3))
    println(fg(4))
    println(lambdaComp(5))
    println(hh(6))
}

// ASSERT: scan error: the unsafe function can only be called rather than as name reference
// ASSERT: scan unsafe_13.cj:13:10
// ASSERT: scan unsafe_13.cj:13:15
// ASSERT: scan unsafe_13.cj:15:39
// ASSERT: scan unsafe_13.cj:19:10
// ASSERT: scan unsafe_13.cj:19:23
// ASSERT: scan unsafe_13.cj:37:14
// ASSERT: scan unsafe_13.cj:37:22
// ASSERT: scan unsafe_13.cj:38:14
// ASSERT: scan unsafe_13.cj:38:19
// ASSERT: scan unsafe_13.cj:39:14
// ASSERT: scan unsafe_13.cj:39:22
// ASSERT: scan 11 errors generated
