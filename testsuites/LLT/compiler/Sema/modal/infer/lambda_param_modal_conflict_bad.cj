// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %cmp_opt %f -Woff all %diag_json 2>&1

func useLocal(_: String @local!) {}
func useHeap(_: String @~local) {}

main() {
    let f = { x =>
        useLocal(x)
        useHeap(x)
    }
}

// ASSERT: scan-1 "DiagKind": "sema_lambdaExpr_must_have_type_annotation",
// ASSERT: scan "Errors": 1,
