// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

@OverflowWrapping
@local! func increment(x: Int64): Int64 {
    return x + 1
}

main() {
    match (1) {
        case _ =>
            @local! func f() {}
            f()
    }
}

// ASSERT: scan "DiagKind": "sema_invalid_global_func_mode",
// ASSERT: scan "DiagKind": "sema_invalid_local_func_type",
// ASSERT: scan "Errors": 2,
