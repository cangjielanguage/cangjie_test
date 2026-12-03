/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan extra argument given for parameter list

// TC-TLO-127a: Call-result callee negative
// Intent: Pin the reporting stage order — f() { } has a call expression as its callee (returning a function type), not a named entity; the arity diagnostic fires before the trailing-legality check when the argument count mismatches. Message becomes the named-entity message = stage-order implementation changed, failing the case.
// Steps:
//   1. Declare: f(): (()->Unit)->Unit returning a function type.
//   2. Trigger: f() { } — empty parens then trailing.
//   3. Assert: scan "extra argument given for parameter list" (NOT the named-entity message — this case pins the stage order itself).

func f(): (()->Unit)->Unit {
    { a => }
}
main() {
    f() { }
}
