// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused %diag_json %n.cj 2>&1 | compare %f
// ASSERT: scan-1 "Severity": "error"
// ASSERT: scan-1 "DiagKind": "sema_used_before_initialization"
// ASSERT: scan-1 "Message": "variable 'sa' is used before initialization"

struct SA {}

func foo() {
    let sa: SA
    var a = VArray<SA, $5>(repeat: sa)
}

main() {
    foo()
    0
}

// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
