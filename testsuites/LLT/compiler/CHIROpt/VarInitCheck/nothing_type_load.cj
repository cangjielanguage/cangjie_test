// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt -O2 %dumpCHIRDebug -Woff unused %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_NothingTypeExprElimination.chirtxt" "Func @_CN7default8FromLoadInE6<init>" | compare %f
// RUN-EXEC: %run main
// ASSERT: scan Nothing& = GetElementRef(
// ASSERT: scan Nothing = Load(
// ASSERT: scan Exit()

class Holder<T> {
    let data: T
    init(data: T) { this.data = data }
}

struct FromLoad<T> {
    let value: Int64
    init(input: Option<Holder<T>>) {
        if (let Some(holder) <- input) {
            let _ = holder.data
        }
        value = 7
    }
}

main(): Int64 {
    let specialized = FromLoad<Nothing>(None)
    let ordinary = FromLoad<Int64>(Some(Holder<Int64>(1)))
    if (specialized.value != 7 || ordinary.value != 7) {
        return 1
    }
    return 0
}
