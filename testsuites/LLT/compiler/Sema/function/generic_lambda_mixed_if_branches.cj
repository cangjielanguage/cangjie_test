// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -Woff unused -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f

func eval<T>(f: Any, b: T): Int64 {
    (f as () -> Int64).getOrThrow()()
}

func both(b: Bool): Unit {
    let y: Int64 = 7
    println(eval({ => if (b) { 1 } else { y } }, b))
    println(eval({ => if (b) { y } else { (1) } }, b))
}

main() {
    both(true)
    both(false)
}

/* SCAN
1
7
7
1
*/
