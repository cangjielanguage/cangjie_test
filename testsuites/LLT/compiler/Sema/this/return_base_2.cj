// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %diag_json %f -o %output

open class C {
    func f(b: Bool) {
        if (b) {
            return C()
        }
        return this
    }
}

class D <: C {
    var dval: Int64 = 42
}

main(): Int64 {
    let d: D = D().f(true)
    println(d.dval)
    return 0
}

// ASSERT: scan-1 sema_mismatched_types
// ASSERT: scan-1 expected 'Class-D', found 'Class-C'
// ASSERT: scan "Errors": 1
