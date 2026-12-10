// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0

// P is promoted through the local's type; Q is written only by SaveClassDecl(P)
// and would keep a zero slot. The open member must be public.

// SEPARATE-FILE: c/c.cj
// EXEC-0: %compiler %noColor --experimental c/c.cj --output-type=chir --output-dir ./c
@NonProduct
features {}
package cmp

private open class Q {
    init() {}
    public open func value(): Int64 { 1 }
}

private class P <: Q {
    init() {}
    public override func value(): Int64 { 2 }
}

public common class G<U> {
    public init() {}

    public common func make(): Int64 {
        let q: Q = P()
        q.value()
    }
}

// SEPARATE-FILE: p/p.cj
// EXEC-0: %compiler %noColor --experimental p/p.cj --common-part-chir=./c/cmp.chir --common-part-cjo=./c/cmp.cjo -o %output
// RUN: %run %output 2>&1 | compare %f
features { os.linux }
package cmp

public specific class G<U> {
}

main(): Unit {
    println(G<Int64>().make())
}

/* SCAN
2
*/
