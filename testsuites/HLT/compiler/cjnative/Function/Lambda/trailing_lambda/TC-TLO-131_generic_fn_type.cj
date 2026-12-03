/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan 2 abc

// TC-TLO-131: Generic function-type param (T)->T without Option
// Intent: Pin that a function type containing a type variable passes as the last param — T is inferred across arguments and the callback executes. Wrong inference or callback not run fails the case.
// Steps:
//   1. Declare: t<T>(a: T, fn: (T)->T) returning fn(a).
//   2. Trigger: t(1) { i => i * 2 } (T=Int64, expect 2) and t("ab") { s => s + "c" } (T=String, expect abc).
//   3. Assert: scan "2 abc".

// Last param is a function type containing a type variable (T)->T: T inferred across arguments + callback executed
func t<T>(a: T, fn: (T)->T): T {
    return fn(a)
}
main() {
    let r1 = t(1) { i => i * 2 }
    let r2 = t("ab") { s => s + "c" }
    println("${r1} ${r2}")
}
