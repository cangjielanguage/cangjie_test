// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0

// Control: an ordinary non-CJMP package. No --experimental, no
// --output-type=chir, so CanSkip4CJMP does not force the private var out and
// there is no reference and no dangling slot.

// SEPARATE-FILE: c/p.cj
// EXEC-0: %compiler %noColor c/p.cj -o %output
// RUN: %run %output 2>&1 | compare %f
package p

private class T {
    init() {}
    func value(): Int64 { 7 }
}

private var v = T()

main(): Unit {
    println(v.value())
}

/* SCAN
7
*/
