/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

func testInterpolation(n: Int64) {
    println("${var a = 0; a = 1; a}")
    println("${var a = 0; a += 1; a}")
    println("${if (n == 1) { var a = 0; a = 1; a } else { 2 }}")
    println("${match (n) { case 1 => var a = 0; a = 1; a case _ => 3 }}")
    println("${let f = {=> var x = 2; x += 2; x}; f()}")
    println("${var a = 0; a = 1; 2 + a}")
    println("${var a: Int64; a = 1; a}")
    println("${let a = 1; a + 2}")
    println("${var a = 0; a = 1; -a}")
    println("${var s = ""; s = "a;b"; s}")
}

main() {
    testInterpolation(1)
}
