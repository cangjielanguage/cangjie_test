// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Local generic functions declared in a lambda body must keep their generic parameter
// types when the lambda's parameter type is solved and the body is re-inferred. Covers
// calls with inferred type arguments, multiple type parameters and an upper bound; all
// of them used to be rejected with a type mismatch because the parameter types had been
// cleared before the body was re-checked.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output

func inferredTypeArg(): Bool {
    let funcF = {
        x => {z: Bool => z}({
            x: Int16 =>
                func local<T0>(v: T0): Bool {
                    true
                };
                local(x)
        }(x))
    }
    return funcF(0)
}

func multipleTypeParams(): Bool {
    let funcF = {
        x => {z: Bool => z}({
            x: Int16 =>
                func local<T, U>(a: T, b: U): Bool {
                    true
                };
                local<Int16, Int16>(x, x)
        }(x))
    }
    return funcF(0)
}

func boundedTypeParam(): Bool {
    let funcF = {
        x => {z: Bool => z}({
            x: Int16 =>
                func local<T>(v: T): Bool where T <: ToString {
                    true
                };
                local<Int16>(x)
        }(x))
    }
    return funcF(0)
}

main(): Int64 {
    if (!inferredTypeArg() || !multipleTypeParams() || !boundedTypeParam()) {
        return 1
    }
    return 0
}
