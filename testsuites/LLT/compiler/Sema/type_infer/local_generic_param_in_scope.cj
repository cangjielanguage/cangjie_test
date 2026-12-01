// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Bounds that mention a type parameter declared outside the call/lambda which
// introduces the placeholder must still be used by inference. This guards against
// dropping legal bounds together with the out-of-scope ones.

// EXEC: %frontendCompiler %typecheck %cmp_opt -Woff all %f

class MyClass<T> {
    func add(t: T) {}
}

class Box<T> {
    func put(t: T) {}
}

func bar<T>(f: (MyClass<T>) -> Unit): Unit {
    return f(MyClass<T>())
}

func barBox<T>(f: (Box<T>) -> Unit): Unit {
    return f(Box<T>())
}

// The bound comes from a parameter of the enclosing generic function.
func outerGeneric<X>(x: X) {
    bar { it => it.add(x) }
}

// The bound is a concrete type, the local function's type parameter is unused.
func concreteParam() {
    bar { it => func local<X>(t: Int64) { it.add(t) } }
}

// The bound comes from a local generic function that encloses the inner call:
// X is in scope at the inner call site even though the local function itself is
// declared inside a lambda.
func enclosingLocal() {
    bar<Int64> { it =>
        func local<X>(x: X) {
            bar { it2 => it2.add(x) }
        }
        local(1)
    }
}

// Same shape as enclosingLocal, but the in-scope type parameter is nested inside
// the bound (Array<X>).
func enclosingLocalNested() {
    barBox<Int64> { b =>
        func local<X>(x: X) {
            barBox { b2 => b2.put([x]) }
        }
        local(1)
    }
}

main() {
    outerGeneric(1)
    concreteParam()
    enclosingLocal()
    enclosingLocalNested()
}
