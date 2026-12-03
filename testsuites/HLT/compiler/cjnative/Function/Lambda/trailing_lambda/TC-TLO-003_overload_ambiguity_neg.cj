/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan ambiguous match
// ASSERT: scan-not trailing lambda cannot be used

// TC-TLO-003: Overload-ambiguity negative for f(Object, ?F) × f(Any, F)
// Intent: Pin that with these two overloads coexisting, both the trailing form and the paren form report overload ambiguity — neither compiles. Either form compiling while the other fails means the two forms resolve differently, which fails the case; the ambiguity must not be reported as the trailing-legality message.
// Steps:
//   1. Declare: f(p: Object, cb: ?()->Unit) and f(p: Any, cb: ()->Unit) coexisting.
//   2. Trigger: both f(C()) { } and f(C(), { => }) — neither may compile.
//   3. Assert: scan "ambiguous match"; scan-not "trailing lambda cannot be used".

class C {}
func f(p: Object, cb: ?()->Unit): Unit {}
func f(p: Any, cb: ()->Unit): Unit {}
main() {
    f(C()) { }
    f(C(), { => })
}
