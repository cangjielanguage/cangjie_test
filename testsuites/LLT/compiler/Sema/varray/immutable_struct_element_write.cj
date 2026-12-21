// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %diag_json %f 2>&1 | compare %f

struct S {
    var v: VArray<Int64, $3> = [0, 0, 0]
    let fixed: VArray<Int64, $1> = [0]

    func write() {
        this.v[0] = 1
        v[1] += 2
        fixed[0] = 3
    }
}

extend S {
    func increment() {
        this.v[2]++
    }
}

// ASSERT: scan-3 sema_cannot_modify_var
// ASSERT: scan sema_cannot_assign_to_immutable
// ASSERT: scan "Errors": 4
