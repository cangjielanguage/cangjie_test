// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0

// Regression: the private annotation class PrivAnno is referenced only by the
// annotation on the common class C, so its constructor is reachable solely
// through the annotation target of a declaration. Before the fix the common
// part writer reserves a declaration slot for it and never fills that slot, and
// the second compile cannot load the .cjo.

// SEPARATE-FILE: c/c.cj
// EXEC-0: %compiler %noColor --experimental c/c.cj --output-type=chir --output-dir ./c
@NonProduct
features {}
package cmp

@Annotation
private class PrivAnno {
    const init() {}
}

@PrivAnno
public common class C {
    public init() {}
}

public func get(): Int64 { 1 }

// SEPARATE-FILE: p/p.cj
// EXEC-0: %compiler %noColor --experimental p/p.cj --common-part-chir=./c/cmp.chir --common-part-cjo=./c/cmp.cjo -o %output
// RUN: %run %output 2>&1 | compare %f
features { os.linux }
package cmp

main(): Unit {
    let c = C()
    println(get())
}

/* SCAN
1
*/
