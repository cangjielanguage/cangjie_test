// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f

open class Base {}
open class Sub <: Base {}
func f<T>(x: T): Unit where T <: Base { println("f T") }
func f<T>(x: Base): Unit { println("f Base") }
class C {
    func f<T>(x: T): Unit where T <: Base { println("m T") }
    func f<T>(x: Base): Unit { println("m Base") }
}
func dispatch<U>(x: U): Unit where U <: Sub { f<U>(x) }

func pick<T>(x: T): Unit { println("generic") }
func pick<T>(x: Int64): Unit { println("fixed") }

class G<T> {
    init(x: T) { println("generic constructor") }
    init(x: Int64) { println("fixed constructor") }
}

main() {
    dispatch(Sub())
    f<Sub>(Sub())
    C().f<Sub>(Sub())
    pick<Int64>(1)
    let _ = G<Int32>(1)
    let _ = G<Int32>(1i32)
}

/* SCAN
f T
f T
m T
fixed
fixed constructor
generic constructor
*/
