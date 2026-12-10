// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0

// Three-phase regression: the private class T is referenced only by the return
// type of a member of an unnamed extend in the middle part. The middle .cjo is
// the corrupt one; the third phase is the one that fails.

// SEPARATE-FILE: c/c.cj
// EXEC-0: %compiler %noColor --experimental c/c.cj --output-type=chir --output-dir ./c
@NonProduct
features {}
package cmp

public func base(): Int64 { 1 }

// SEPARATE-FILE: p1/p1.cj
// EXEC-0: %compiler %noColor --experimental p1/p1.cj --common-part-chir=./c/cmp.chir --common-part-cjo=./c/cmp.cjo --output-type=chir --output-dir ./p1
features {}
package cmp

private class T { init() {} }

extend Int64 { func toT(): T { T() } }

public func get(): Int64 { base() }

// SEPARATE-FILE: p2/p2.cj
// EXEC-0: %compiler %noColor --experimental p2/p2.cj --common-part-chir=./p1/cmp.chir --common-part-cjo=./p1/cmp.cjo -o %output
// RUN: %run %output 2>&1 | compare %f
package cmp

main(): Unit {
    println(get())
}

/* SCAN
1
*/
