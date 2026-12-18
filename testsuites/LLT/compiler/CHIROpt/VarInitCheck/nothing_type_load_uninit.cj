// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC-1: %compiler %cmp_opt %diag_json %dumpCHIRDebug -Woff unused %f > diagnostics.log 2>&1
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_NothingTypeExprElimination.chirtxt" "Func @_CN7default1C6<init>Hv" > constructor.chirtxt
// EXEC-PIPE-0: %cat diagnostics.log constructor.chirtxt | compare %f
// ASSERT: scan-1 "Severity": "error"
// ASSERT: scan-1 "DiagKind": "chir_used_before_initialization"
// ASSERT: scan "Message": "variable 'payload' is used before initialization"
// ASSERT: scan Nothing = Load(
// ASSERT: scan Exit() // skip: vic

func fail(): Nothing {
    throw Exception("load")
}

class C {
    let value: Int64
    init() {
        var payload: Nothing
        try {
            payload = fail()
        } catch (_: Exception) {
        }
        let _ = payload
        value = 7
    }
}

main(): Int64 {
    return 0
}
