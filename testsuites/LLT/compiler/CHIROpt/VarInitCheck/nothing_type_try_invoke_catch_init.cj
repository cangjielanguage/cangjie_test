// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %dumpCHIRDebug -Woff unused %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_NothingTypeExprElimination.chirtxt" "Func @_CN7default13FromTryInvoke6<init>" | compare %f
// RUN-EXEC: %run main
// ASSERT: scan Nothing = TryInvoke(
// ASSERT: scan Exit() // skip: vic

interface Stopper {
    func fail(): Nothing
}

class Thrower <: Stopper {
    public func fail(): Nothing {
        throw Exception("try-invoke")
    }
}

class FromTryInvoke {
    let value: Int64
    init(run: Bool, stopper: Stopper) {
        if (run) {
            try {
                stopper.fail()
            } catch (e: Exception) {
                if (e.message != "try-invoke") {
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
    if (FromTryInvoke(false, Thrower()).value != 7) {
        return 1
    }
    if (FromTryInvoke(true, Thrower()).value != 9) {
        return 2
    }
    return 0
}
