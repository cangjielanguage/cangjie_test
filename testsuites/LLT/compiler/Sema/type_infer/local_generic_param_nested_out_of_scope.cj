// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// The out-of-scope type parameter may also be nested inside a bound: Array<X>,
// Option<X>, a tuple, a generic class argument or the return type of a function type.
// All of them have to be dropped, otherwise the type of the bar call still mentions a
// type parameter declared by a local function inside the lambda. Each variant must be
// rejected instead of crashing.

// ERRCHECK: %compiler %cmp_opt %diag_json %compile_lib_opt %f -o %output
// ASSERT: scan-5 sema_lambdaExpr_must_have_type_annotation
// ASSERT: scan-1 "Errors": 5

class Box<T> {
    func put(t: T) {}
}

func bar<T>(f: (Box<T>) -> Unit): Unit {
    return f(Box<T>())
}

func arrayBound() {
    bar {
        b => func localArray<X>(t: X) {
            b.put([t])
        }
    }
}

func optionBound() {
    bar {
        b => func localOption<X>(t: X) {
            b.put(Some(t))
        }
    }
}

func tupleBound() {
    bar {
        b => func localTuple<X>(t: X) {
            b.put((t, 1))
        }
    }
}

func classArgBound() {
    bar {
        b => func localClass<X>(t: X) {
            b.put(Box<X>())
        }
    }
}

func funcRetBound() {
    bar {
        b => func localFuncRet<X>(t: X) {
            let h = { => t }
            b.put(h)
        }
    }
}

main() {
    arrayBound()
    optionBound()
    tupleBound()
    classArgBound()
    funcRetBound()
}
