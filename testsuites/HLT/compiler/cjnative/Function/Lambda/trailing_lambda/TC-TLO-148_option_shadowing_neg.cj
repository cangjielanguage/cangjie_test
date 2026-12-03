/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan mismatched types
// ASSERT: scan-not trailing lambda cannot be used

// TC-TLO-148: User-defined same-name Option doesn't hijack the trailing judgment
// Intent: Pin judgment by type identity, not by name — after the user defines a same-name enum Option<T>, trailing with it as the last param must be rejected: the judgment only accepts the standard-library Option; the same-name type stripped is neither a function nor the standard Option, so wrapping semantics cannot be hijacked. If the judgment switched to name-based, this case would compile and fail. The ?F sugar always binds the standard type, unaffected.
// Steps:
//   1. Declare: enum Option<T> { | Some(T) | None } (same name as the standard library); f(fn: Option<(Int64)->Int64>) (the spelling resolves to the user-defined type).
//   2. Trigger: trailing f { i => i * 2 } compile.
//   3. Assert: compile fails, reporting mismatched types (argument-check stage); not the trailing-legality message "trailing lambda cannot be used" — rejection comes from the type check, pinning the rejection stage.

enum Option<T> {
    | Some(T)
    | None
}
func f(fn: Option<(Int64) -> Int64>): Int64 {
    if (let Some(g) <- fn) { g(1) } else { -1 }
}
main() {
    let r = f { i => i * 2 }
    println(r)
}
