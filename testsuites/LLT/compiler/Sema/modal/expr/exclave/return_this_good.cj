// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %cmp_opt %f -o %output
// EXEC: %run %run_opt %output

open class C {
    func endsWithDeclaration(this @local!) {
        exclave { let x = 1 }
    }
    func declared(this @local?): This @local? {
        exclave { this.source() }
    }
    func inferred(this @local?) {
        exclave { this }
    }
    func source(this @local?): This @local? {
        return this
    }
    exclave func viaIf(this @local?, c: Bool): This @local? {
        if (c) {
            return if (c) { this } else { this }
        }
        this
    }
}

class D <: C {
    public var dv: Int64 = 42
    init() {}
}

main() {
    let d = D()
    let a: D @local? = d.declared()
    let b: D @local? = d.inferred()
    println("${a.dv} ${b.dv} ${d.viaIf(false).dv}")
}

/* SCAN
42 42 42
*/
