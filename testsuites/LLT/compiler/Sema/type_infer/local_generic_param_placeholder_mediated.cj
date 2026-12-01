// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// The bound may reach the call's placeholder through an intermediate placeholder of a
// generic helper call inside the local function. Such a chain must not make the call's
// type argument refer to a type parameter declared inside the lambda; both the direct
// helper result and a local variable holding it must be rejected instead of crashing.

// ERRCHECK: %compiler %cmp_opt %diag_json %compile_lib_opt %f -o %output
// ASSERT: scan-2 sema_lambdaExpr_must_have_type_annotation
// ASSERT: scan-1 "Errors": 2

class MyClass<T> {
    func add(t: T) {}
}

func bar<T>(f: (MyClass<T>) -> Unit): Unit {
    return f(MyClass<T>())
}

func helper<X>(x: X): X {
    return x
}

func viaHelperResult() {
    bar {
        it => func localA<U>(u: U) {
            it.add(helper(u))
        }
    }
}

func viaLocalVar() {
    bar {
        it => func localB<U>(u: U) {
            let v = helper(u)
            it.add(v)
        }
    }
}

main() {
    viaHelperResult()
    viaLocalVar()
}
