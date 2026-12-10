// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0

// Control: the private interface I is referenced only by the return type of a
// member of an unnamed extend in a CJMP common part. Interfaces are exported by
// the current analysis, so I gets a declaration slot and the .cjo loads. This
// case must pass before and after the companion fix.

// SEPARATE-FILE: c/c.cj
// EXEC-0: %compiler %noColor --experimental c/c.cj --output-type=chir --output-dir ./c
@NonProduct
features {}
package cmp

private interface I {}
private class T <: I { init() {} }

extend Int64 { func toI(): I { T() } }

public func get(): Int64 { 1 }

// SEPARATE-FILE: p/p.cj
// EXEC-0: %compiler %noColor --experimental p/p.cj --common-part-chir=./c/cmp.chir --common-part-cjo=./c/cmp.cjo -o %output
// RUN: %run %output 2>&1 | compare %f
features { os.linux }
package cmp

main(): Unit {
    println(get())
}

/* SCAN
1
*/
