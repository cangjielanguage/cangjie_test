// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt -O2 %dumpCHIRDebug -Woff unused %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_NothingTypeExprElimination.chirtxt" "Func @_CN7default9FromTupleInE6<init>" | compare %f
// RUN-EXEC: %run main
// ASSERT: scan Nothing = Field(
// ASSERT: scan Exit()

struct FromTuple<T> {
    let value: Int64
    init(input: Option<(T, Int64)>) {
        if (let Some(pair) <- input) {
            let _ = pair[0]
        }
        value = 7
    }
}

main(): Int64 {
    let specialized = FromTuple<Nothing>(None)
    let ordinary = FromTuple<Int64>(Some((1, 2)))
    if (specialized.value != 7 || ordinary.value != 7) {
        return 1
    }
    return 0
}
