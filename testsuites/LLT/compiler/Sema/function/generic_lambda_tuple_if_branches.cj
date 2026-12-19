// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -Woff unused -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f

func eval<T>(f: Any, b: T): (Int64, (Int64, Int64)) {
    (f as () -> (Int64, (Int64, Int64))).getOrThrow()()
}

func check(b: Bool) {
    let x: Int64 = 7
    let y: Int64 = 8
    let z: Int64 = 9
    let (a, (c, d)) = eval({ => if (b) { (1, (2, 3)) } else { (x, (y, z)) } }, b)
    println(a)
    println(c)
    println(d)
}

main() {
    check(true)
    check(false)
}

/* SCAN
1
2
3
7
8
9
*/
