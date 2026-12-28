// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %f -Woff all %diag_json 2>&1 | compare %f

interface J<T> {}
interface I1<T> <: J<T> {}
interface I2<T> <: J<T> {}
class C <: I1<Int64> & I2<Bool> {}

func select<A, B, X, Y>(a: A, x: X, b: B, y: Y): Y where A <: J<B>, X <: J<Y> {
    y
}

func pair<A, B, X, Y>(a: A, x: X, b: B, y: Y): (B, (Y, B), Int64) where A <: J<B>, X <: J<Y> {
    (b, (y, b), 1)
}

main() {
    let n: Int64 = 3
    let badArg: Bool = select(C(), C(), "text", true)
    let badResult: Bool = select(C(), C(), true, n)
    let repeated: (Int64, (Bool, Bool), Int64) = pair(C(), C(), n, true)
    let fixed: (Int64, (Bool, Int64), Bool) = pair(C(), C(), n, true)
}

// ASSERT: scan-4 "DiagKind": "sema_unable_to_infer_generic_func",
// ASSERT: scan "Errors": 4,
