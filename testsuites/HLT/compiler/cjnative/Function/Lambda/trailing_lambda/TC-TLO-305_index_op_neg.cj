/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan trailing closure can only be used on function calls with function or variable names

// TC-TLO-305: Operator-call trailing negative
// Intent: Pin that only function-call syntax takes trailing — operator calls (index a[i], arithmetic a+b) are rejected regardless of user overloads or a function-type last param (user-defined operator func [](i, fn: ?F) with x[0] { λ } rejected with the same message). Any form accepted fails the case.
// Steps:
//   1. Declare: builtin Array; class Idx with user-defined operator func [](i: Int64, fn: ?(Int64)->Int64); class Add with operator func +(other: Int64, fn: ?(Int64)->Int64).
//   2. Trigger: builtin index arr[0] { i => i }, user index x[0] { i => i * 10 }, arithmetic a + 1 { i => i * 10 } — none may compile.
//   3. Assert: scan "trailing closure can only be used on function calls with function or variable names" (same message for all three).

class Idx {
    var arr: Array<Int64> = [1, 2, 3]
    operator func [](i: Int64, fn: ?(Int64)->Int64): Int64 {
        if (let Some(f) <- fn) { f(arr[i]) } else { arr[i] }
    }
}
class Add {
    operator func +(other: Int64, fn: ?(Int64)->Int64): Int64 {
        if (let Some(f) <- fn) { f(other) } else { other }
    }
}
main() {
    let arr = [1, 2]
    let r1 = arr[0] { i => i }
    let x = Idx()
    let r2 = x[0] { i => i * 10 }
    let a = Add()
    let r3 = a + 1 { i => i * 10 }
    println("${r1} ${r2} ${r3}")
}
