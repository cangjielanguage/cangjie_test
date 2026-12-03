// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused %diag_json %n.cj 2>&1 | compare %f
// ASSERT: scan-1 "Severity": "error"
// ASSERT: scan-1 "DiagKind": "sema_used_before_initialization"
// ASSERT: scan-1 "Message": "variable 'a' is used before initialization"

func foo(cond: Bool) {
    var a : VArray<Int64, $5>
    if (cond) {
        a = [1,2,3,4,5]
    }
    a
}

main() {
    0
}

// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
