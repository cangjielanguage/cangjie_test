// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A named argument supplies the type argument for a variadic enum pack.
// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

enum E<T> {
    | Empty
    | Item(T)
}

func pick<T>(items: Array<E<T>>, witness!: Array<T>): T {
    println(items.size)
    witness[0]
}

main() {
    let witness: Array<Int64> = [1]
    let item: E<Int64> = E.Item(1)
    println(pick((Empty), item, witness: witness))
}

/* SCAN
2
1
*/
