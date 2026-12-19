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

func check(b: Bool) {
    let y: Int64 = 7
    println(eval({ => match (b) { case true => 1; case false => y } }, b))
    println(eval({ => match (b) { case true => 1; case false => 2 } }, b))
    println(eval({ => try { if (!b) { throw Exception() }; 1 } catch (_: Exception) { y } }, b))
}

main() {
    check(true)
    check(false)
}

/* SCAN
1
1
1
7
2
7
*/
