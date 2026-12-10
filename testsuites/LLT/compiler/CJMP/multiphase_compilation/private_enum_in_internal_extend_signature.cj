// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0

// Control: the private enum E is referenced only by the return type of a member
// of an unnamed extend in a CJMP common part. Enums are exported by the current
// analysis, so E gets a declaration slot and the .cjo loads. This case must
// pass before and after the companion fix.

// SEPARATE-FILE: c/c.cj
// EXEC-0: %compiler %noColor --experimental c/c.cj --output-type=chir --output-dir ./c
@NonProduct
features {}
package cmp

private enum E { | A }

extend Int64 { func toE(): E { E.A } }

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
