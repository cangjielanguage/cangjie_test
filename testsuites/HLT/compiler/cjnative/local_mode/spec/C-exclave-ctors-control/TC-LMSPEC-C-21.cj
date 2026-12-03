/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan PASS-C21-A
// ASSERT: scan-not FAIL

// TC-LMSPEC-C-21: Returning an internal Copyable local! value into a local! return type is legal
// Intent: Pin that the return whitelist admits an expression whose type implements Copyable and whose mode is local! when the return type is not an interface — an internal Int64 @local! returns without any exemption ceremony; rejection turns the case red.
// Steps:
//   1. Declare: fLeg4(): Int64 @local! { let x: Int64 @local! = 9; return x }; assertion by the returned value.
//   2. Trigger: fLeg4() from main.
//   3. Assert: scan PASS-C21-A; scan-not FAIL — g==9.

func fLeg4(): Int64 @local! {
    let x: Int64 @local! = 9
    return x
}

main(): Int64 {
    let g: Int64 @local! = fLeg4()
    if (g == 9) {
        println("PASS-C21-A")
        return 0
    }
    println("FAIL-C21-A g=${g}")
    return 1
}
