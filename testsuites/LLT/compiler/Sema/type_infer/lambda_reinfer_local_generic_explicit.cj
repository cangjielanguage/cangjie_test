// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A local generic function declared in a lambda body must keep its generic parameter
// type when the lambda's parameter type is solved and the body is re-inferred. A call
// with an explicit type argument used to crash the compiler in FillTypeArgumentsTy,
// where the cleared parameter type failed to cast to GenericsTy.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output

func callLocalGeneric(): Bool {
    let funcF = {
        x => {z: Bool => z}({
            x: Int16 =>
                func local<T0>(): Bool {
                    true
                };
                local<Int16>();
        }(x))
    }
    return funcF(0)
}

main(): Int64 {
    if (!callLocalGeneric()) {
        return 1
    }
    return 0
}
