/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan mismatched types

// gc-issue-1378-composite-arg-check-exempt: composite expressions as arguments keep the external @local! check
// Intent: Passing an if/match/try composite expression directly as an @local! argument must run the same external @local! check as routing the same value through an intermediate @local? variable: with parameters p and q of external @local! origin, take(if (flag) { p } else { q }) must be rejected. A blanket exemption for composite argument expressions turns this case red.
// Steps:
//   1. Declare: take(s: String @local!): Int64; four callers f0..f3 passing if/match/try composite expressions built from external @local! parameters (one branch carries an internal @local! literal).
//   2. Trigger: the four composite-expression argument calls; main body empty.
//   3. Assert: compile-time rejection anchored on the mismatched-types diagnostic; binding the same composite value to an intermediate String @local? variable and calling take(tmp) is rejected with the same diagnostic, so the direct spelling must not be exempt.

func take(s: String @local!): Int64 { return s.size }

func f0(flag: Bool, p: String @local!, q: String @local!): Int64 {
    return take(if (flag) { p } else { q })
}

// same if-expression spelling, one branch carrying an internal @ local! value
func f1(flag: Bool, p: String @local!): Int64 {
    let a: String @local! = "ab"
    return take(if (flag) { a } else { p })
}

// match expression
func f2(flag: Bool, p: String @local!): Int64 {
    let a: String @local! = "ab"
    return take(match (flag) { case true => a; case false => p })
}

// try-catch expression
func f3(p: String @local!): Int64 {
    let a: String @local! = "ab"
    return take(try { a } catch (e: Exception) { p })
}

main() {}
