// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC: %run %run_opt %output %run_args

class Box<T> {
    let value: T
    init(x: T) { value = x }
}
type Inner<X> = Box<Array<X>>
type Fixed = Inner<String>
type Outer<Y> = Inner<Y>

main(): Int64 {
    let fixed = Fixed(["ok"])
    let inferred = Outer([42])
    if (fixed.value[0] != "ok" || inferred.value[0] != 42) {
        return 1
    }
    0
}
