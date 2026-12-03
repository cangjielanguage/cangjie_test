/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan unimplemented interface function

// neg-LMSPEC-C-11: Overriding with a different this mode fails to discharge the interface obligation
// Intent: Pin that the override's this mode specifier must exactly match the overridden declaration — an interface method declared this @ ~local implemented as this @ local? leaves the class abstract and fails to compile; acceptance of the mismatched override turns this case red.
// Steps:
//   1. Declare: interface I with f(this @ ~local, s: String): Unit, class C <: I implementing f(this @ local?, s).
//   2. Trigger: the class declaration itself, compiled.
//   3. Assert: compile must fail, scan "unimplemented interface function".

interface I {
    func f(this @ ~local, s: String): Unit
}

class C <: I {
    public func f(this @ local?, s: String): Unit { println("c-f") }
}

main(): Int64 { 0 }
