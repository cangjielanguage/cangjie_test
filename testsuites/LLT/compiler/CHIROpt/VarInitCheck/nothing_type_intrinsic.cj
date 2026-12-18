// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt -O2 %dumpCHIRDebug -Woff unused %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_NothingTypeExprElimination.chirtxt" "Func @_CN7default13FromIntrinsicInE6<init>" | compare %f
// RUN-EXEC: %run main
// ASSERT: scan Nothing = Intrinsic(zeroValue<Nothing>)
// ASSERT: scan Exit()

struct FromIntrinsic<T> {
    let value: Int64
    init(run: Bool) {
        if (run) {
            let _ = unsafe { zeroValue<T>() }
        }
        value = 7
    }
}

main(): Int64 {
    let specialized = FromIntrinsic<Nothing>(false)
    let ordinary = FromIntrinsic<Int64>(true)
    if (specialized.value != 7 || ordinary.value != 7) {
        return 1
    }
    return 0
}
