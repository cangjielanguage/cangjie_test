// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A local generic function declared in a lambda nested inside the lambda whose body is
// re-inferred must keep its generic parameter type. The re-inference walk reaches the
// declaration at any depth, so the clearing used to break the cast in FillTypeArgumentsTy
// for the nested call as well.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output

func callNestedLocalGeneric(): Bool {
    let funcF = {
        x => {z: Bool => z}({
            x: Int16 =>
                { y: Int16 =>
                    func local<T0>(): Bool {
                        true
                    };
                    local<Int16>()
                }(x)
        }(x))
    }
    return funcF(0)
}

main(): Int64 {
    if (!callNestedLocalGeneric()) {
        return 1
    }
    return 0
}
