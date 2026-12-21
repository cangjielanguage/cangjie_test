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
    var dField: Int64 = 42

    func onlyD(): Int64 {
        return dField + 100
    }
}

main(): Int64 {
    let x = D().f(true)
    println(x.onlyD())
    0
}

// ASSERT: scan-1 sema_not_member_of
// ASSERT: scan "Errors": 1
