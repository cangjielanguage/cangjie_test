// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0

// Property variant of private_class_ctor_in_common_generic_body.cj. In c/c.cj
// the getter body of the property of a generic common class references the
// private class P, and the body must be walked by the export analysis. In
// p/p.cj the platform part is compiled as a dylib and only 'public common var y'
// makes it a common package, so the writer serializes the getter body of the
// private property q while no export analysis runs; the private class Q must
// still get a declaration slot, or main.cj cannot load the .cjo.

// SEPARATE-FILE: c/c.cj
// EXEC-0: %compiler %noColor --experimental c/c.cj --output-type=chir --output-dir ./c
@NonProduct
features {}
package cmp

private class P {
    init() {}
    func value(): Int64 { 7 }
}

public common class G<U> {
    public init() {}

    public prop p: Int64 {
        get() {
            let x = P()
            x.value()
        }
    }
}

// SEPARATE-FILE: p/p.cj
// EXEC-0: %compiler %noColor --experimental p/p.cj --common-part-chir=./c/cmp.chir --common-part-cjo=./c/cmp.cjo --output-type=dylib
features { os.linux }
package cmp

public specific class G<U> {
    public common var y: Int64 = 3000

    private prop q: Int64 {
        get() {
            let x = Q()
            x.value()
        }
    }

    public func get(): Int64 {
        q
    }
}

private class Q {
    init() {}
    func value(): Int64 { 8 }
}

// SEPARATE-FILE: main.cj
// EXEC-0: %compiler %noColor main.cj -lcmp -L. --import-path=. -o %output
// RUN: %run %output 2>&1 | compare %f
import cmp.*

main(): Unit {
    let g = G<Int64>()
    println(g.p)
    println(g.get())
    println(g.y)
}

/* SCAN
7
8
3000
*/
