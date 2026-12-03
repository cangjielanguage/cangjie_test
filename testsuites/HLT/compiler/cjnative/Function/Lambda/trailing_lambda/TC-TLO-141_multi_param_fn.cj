/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan 5 7

// TC-TLO-141: Multi-param function type trailing
// Intent: Pin the multi-param shape — a multi-param function type (Int64,Int64)->Int64 as the last param: leading args and trailing coexist, and the lambda's multi-param list infers completely. Wrong param-list inference fails the case.
// Steps:
//   1. Declare: f(a: Int64, b: Int64, g: (Int64,Int64)->Int64) returns g(a,b); f2(g: (Int64,Int64)->Int64) returns g(3,4).
//   2. Trigger: f(1, 2) { x, y => x + 2 * y } (expect 5); f2 { x, y => x + y } (expect 7).
//   3. Assert: scan "5 7".

func f(a: Int64, b: Int64, g: (Int64, Int64) -> Int64): Int64 {
    g(a, b)
}
func f2(g: (Int64, Int64) -> Int64): Int64 {
    g(3, 4)
}
main() {
    let r1 = f(1, 2) { x, y => x + 2 * y }
    let r2 = f2 { x, y => x + y }
    println("${r1} ${r2}")
}
