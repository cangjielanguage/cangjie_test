/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan found 'Class-Exception'

// neg-LMSPEC-E-29: A catch-bound exception is rejected at an @local! slot
// Intent: The catch binding e is a ~local variable, and ~local is not a submode of @local!, so passing it to sinkE(e: Exception @ local!) must be rejected. A regression that types the binding as @local! or accepts the call turns this case red.
// Steps:
//   1. Declare: the ~local catch binding against an @local! call rule.
//   2. Trigger: try { throw Exception("boom") } catch (e: Exception) { sinkE(e) } with sinkE(e: Exception @ local!).
//   3. Assert: compile-time rejection anchored on `found 'Class-Exception'` (bare type proves ~local; compile stage).

func sinkE(e: Exception @ local!): Unit { }

main(): Int64 {
    try {
        throw Exception("boom")
    } catch (e: Exception) {
        sinkE(e)
    }
    return 0
}
