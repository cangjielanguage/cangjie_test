// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %diag_json %f 2>&1

open class C {
    func mixed1(this @local?, b: Bool) {
        if (b) { return C() }
        exclave { this }
    }
    func mixed2(this @local?, c: Bool) {
        exclave {
            if (c) { C() } else { this }
        }
    }
    func mixed3(this @local?, e: Bool) {
        if (e) { exclave { C() } }
        return this
    }
    func mixed4(this @local?, f: Bool) {
        exclave {
            if (f) { return C() }
            this
        }
    }
}

class D <: C {
    public var dv: Int64 = 42
    init() {}
    func check(): Int64 {
        let c: D @local? = mixed1(true)
        let d: D @local? = mixed2(false)
        let e: D @local? = mixed3(true)
        let f: D @local? = mixed4(true)
        0
    }
}

main() {}

// ASSERT: scan-4 sema_mismatched_types
// ASSERT: scan-4 found 'Class-C @local
// ASSERT: scan "Errors": 4
