// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %dumpCHIRDebug -Woff unused %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_NothingTypeExprElimination.chirtxt" "Func @_CN7default12FromTryApply6<init>" | compare %f
// RUN-EXEC: %run main
// ASSERT: scan Nothing = TryApply(
// ASSERT: scan Exit() // skip: vic

func fail(): Nothing {
    throw Exception("try-apply")
}

class FromTryApply {
    let value: Int64
    init(run: Bool) {
        if (run) {
            try {
                fail()
            } catch (e: Exception) {
                if (e.message != "try-apply") {
                    throw e
                }
                value = 9
            }
        } else {
            value = 7
        }
    }
}

main(): Int64 {
    if (FromTryApply(false).value != 7) {
        return 1
    }
    if (FromTryApply(true).value != 9) {
        return 2
    }
    return 0
}
