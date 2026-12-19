// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

func pack<T>(values: Array<Option<T>>): Array<Option<T>> {
    values
}

func prefixed<T>(prefix: Int64, values: Array<Option<T>>): Array<Option<T>> {
    print(prefix)
    values
}

func count<T>(values: Array<Option<T>>) {
    print(" ${values.size}")
}

func show(values: Array<Option<Int64>>) {
    for (value in values) {
        match (value) {
            case Some(item) => print(" ${item}")
            case None => print(" none")
        }
    }
    println()
}

main() {
    let first = pack<Int64>(None, Some(1))
    let middle = pack<Int64>(Some(2), None, Some(3))
    let last = pack<Int64>(Some(4), None)
    let qualified = prefixed<Int64>(10, ((None)), Some(5), Option.None)
    show(qualified)
    show(first)
    show(middle)
    show(last)
    count(None, Some(1))
    println()
    let inferred = pack(None, Some(1))
    let anyTarget: Array<Option<Any>> = inferred
    println(anyTarget.size)
}

/* SCAN
10 none 5 none
 none 1
 2 none 3
 4 none
 2
2
*/
