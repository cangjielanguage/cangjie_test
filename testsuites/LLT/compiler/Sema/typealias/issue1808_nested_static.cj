// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC: %run %run_opt %output %run_args

class Box<T> {
    static func echo(x: T): T { x }
}
type Inner<X> = Box<Array<X>>
type Outer<Y> = Inner<Y>

main(): Int64 {
    let explicit = Outer<Int64>.echo([42])
    let inferred = Outer.echo([43])
    if (explicit[0] != 42 || inferred[0] != 43) {
        return 1
    }
    0
}
