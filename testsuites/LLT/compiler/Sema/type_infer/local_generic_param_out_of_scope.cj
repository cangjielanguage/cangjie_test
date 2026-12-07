// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A type parameter declared by a local function inside a lambda argument must not be
// used as the type argument of the enclosing generic call: it is not in scope at the
// call site. `it.add(t)` gives the placeholder T of the bar call the bound X <: T, but
// X is declared by `local`, so the bound is dropped and bar's T cannot be inferred.
// This used to produce an ill-scoped type and crash the compiler (UsersForum#3196).

// ERRCHECK: %compiler %cmp_opt %diag_json %compile_lib_opt %f -o %output
// ASSERT: scan-1 sema_lambdaExpr_must_have_type_annotation
// ASSERT: scan-1 "Errors": 1

class MyClass<T> {
    func add(t: T) {}
}

func bar<T>(f: (MyClass<T>) -> Unit): Unit {
    return f(MyClass<T>())
}

func foo() {
    bar {
        it => func local<X>(t: X) {
            it.add(t)
        }
    }
}

main() {
    foo()
}
