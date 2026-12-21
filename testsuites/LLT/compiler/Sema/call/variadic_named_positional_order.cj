// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %diag_json %f 2>&1 | compare %f

func f(a: Int64, rest: Array<Int64>, g!: (Int64) -> Int64, h!: (Int64) -> Int64): Int64 {
    a + rest.size + g(1) + h(2)
}
main(): Int64 {
    let y = f(1, 2, g: { i => i }, 3) { j => j }
    println(y)
    0
}

// ASSERT: scan sema_unordered_arguments
// ASSERT: scan "Errors": 1
