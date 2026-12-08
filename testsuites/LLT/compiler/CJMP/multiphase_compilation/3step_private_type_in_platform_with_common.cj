// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0

// Regression: p2 is compiled as a dylib, not as CHIR, so Sema's export analysis
// is not run there. Still, `public common var y` makes package->hasCommon true
// and the writer must place the private class T in the reserved declaration
// slot; otherwise the .cjo p2 produces cannot be loaded by main.cj.

// SEPARATE-FILE: c/c.cj
// EXEC-0: %compiler %noColor --experimental c/c.cj --output-type=chir --output-dir ./c
@NonProduct
features {}
package cmp

public common class A {
    public init() {}
}

// SEPARATE-FILE: p1/p1.cj
// EXEC-0: %compiler %noColor --experimental p1/p1.cj --common-part-chir=c/cmp.chir --common-part-cjo=c/cmp.cjo --output-type=chir --output-dir ./p1
package cmp

public specific class A {
    public var b = 2
}

// SEPARATE-FILE: p2/p2.cj
// EXEC-0: %compiler %noColor --experimental p2/p2.cj --common-part-chir=p1/cmp.chir --common-part-cjo=p1/cmp.cjo --output-type=dylib
features { os.linux }
package cmp

public specific class A {
    public var c = 3
    public common var y: Int64 = 3000
}

private class T {
    init() {}
    func value(): Int64 { 7 }
}

private var v = T()

public func get(): Int64 { v.value() }

// SEPARATE-FILE: main.cj
// EXEC-0: %compiler %noColor main.cj -lcmp -L. --import-path=. -o %output
// RUN: %run %output 2>&1 | compare %f
import cmp.*

main(): Unit {
    let a = A()
    println(get())
    println(a.y)
}

/* SCAN
7
3000
*/
