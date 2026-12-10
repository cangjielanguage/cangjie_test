// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0

// Regression: the private class T is referenced only by the type of the private
// global let v, which the writer force-exports for a CHIR source set. Before the
// fix T keeps a zero declaration-table slot and the next compile cannot load the
// .cjo.

// SEPARATE-FILE: c/c.cj
// EXEC-0: %compiler %noColor --experimental c/c.cj --output-type=chir --output-dir ./c
@NonProduct
features {}
package cmp

private class T {
    init() {}
    func value(): Int64 { 7 }
}

private let v: T = T()

public func get(): Int64 { v.value() }

// SEPARATE-FILE: p/p.cj
// EXEC-0: %compiler %noColor --experimental p/p.cj --common-part-chir=./c/cmp.chir --common-part-cjo=./c/cmp.cjo -o %output
// RUN: %run %output 2>&1 | compare %f
features { os.linux }
package cmp

main(): Unit {
    println(get())
}

/* SCAN
7
*/
