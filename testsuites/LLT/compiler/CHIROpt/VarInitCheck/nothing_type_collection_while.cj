// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt -O2 %dumpCHIRDebug -Woff unused %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_NothingTypeExprElimination.chirtxt" "Func @_CN7default7CountedInE6<init>" | compare %f
// RUN-EXEC: %run main
// ASSERT: scan Nothing = Field(
// ASSERT: scan WHILE_EXPR
// ASSERT: scan StoreElementRef(

struct Counted<T> {
    let len: Int64
    init(elements: Collection<T>) {
        var count = 0
        let it = elements.iterator()
        while (let Some(value) <- it.next()) {
            count++
        }
        this.len = count
    }
}

main(): Int64 {
    let empty = Counted<Nothing>(Array<Nothing>())
    let nonempty = Counted<Int64>([1, 2, 3])
    if (empty.len != 0 || nonempty.len != 3) {
        return 1
    }
    return 0
}
