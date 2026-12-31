// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// ASSERT: scan r=11,28,10,12,17,22,1

class Box<T> {
    static var c: Int64 = 10

    func makeLocalGeneric(): CFunc<(Int64) -> Int64> {
        { x: Int64 =>
            func local<U>(a: U): U {
                let id = { z: U => z }
                id(a)
            }
            let f: (Int64) -> Int64 = local<Int64>
            local(x) + f(x + 1)
        }
    }

    func makeNestedAndStatic(): CFunc<(Int64) -> Int64> {
        let maker = { =>
            let cb: CFunc<(Int64) -> Int64> = { x: Int64 =>
                var sum: Int64 = Box<T>.c
                for (i in 0..3) {
                    let f = { a: Int64 =>
                        let g = { b: Int64 => a + b }
                        g(i)
                    }
                    sum += f(x)
                }
                sum
            }
            cb
        }
        maker()
    }
}

extend<T> Box<T> {
    static func extMake(): CFunc<(Int64) -> Int64> {
        { x: Int64 =>
            func id<U>(v: U): U { v }
            let g: (Int64) -> Int64 = id<Int64>
            let h = { y: Int64 => g(y) + id(y) }
            h(x)
        }
    }
}

func topGeneric<T>(): CFunc<(Int64) -> Int64> {
    { x: Int64 =>
        let inner: CFunc<(Int64) -> Int64> = { z: Int64 =>
            let k = { w: Int64 => w + 7 }
            k(z)
        }
        unsafe { inner(x) }
    }
}

class Pair<A, B> {}

extend<U1, U2> Pair<U2, U1> {
    static func pairMake(): CFunc<(Int64) -> Int64> {
        { x: Int64 =>
            func helper(v: Int64): Int64 { v + 12 }
            let f: (Int64) -> Int64 = helper
            f(x)
        }
    }
}

extend CPointer<Bool> {
    static func ptrMake(): CFunc<(Int64) -> Int64> {
        { x: Int64 =>
            func helper(v: Int64): Int64 { v + 17 }
            let f: (Int64) -> Int64 = helper
            f(x)
        }
    }
}

open class Base {
    static func wrap(f: CFunc<() -> Int64>): Int64 {
        unsafe { f() }
    }
}

class Derived<T> <: Base {
    static func makeDesugaredLocalGeneric(): CFunc<() -> Int64> {
        { =>
            wrap({ => func id<U>(x: U): U { x }; id(1) })
        }
    }
}

main(): Int64 {
    let b = Box<Int64>()
    let f1 = b.makeLocalGeneric()
    let f2 = b.makeNestedAndStatic()
    let f3 = Box<String>.extMake()
    let f4 = topGeneric<Bool>()
    let f5 = Pair<String, Int64>.pairMake()
    let f6 = CPointer<Bool>.ptrMake()
    let f7 = Derived<Int64>.makeDesugaredLocalGeneric()
    unsafe { println("r=${f1(5)},${f2(5)},${f3(5)},${f4(5)},${f5(5)},${f6(5)},${f7()}") }
    0
}
