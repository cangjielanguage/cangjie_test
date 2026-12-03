/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan the object thrown must derive from

// neg-LMSPEC-C-28: Throwing a local!-mode exception value is rejected
// Intent: Pin that the type of a thrown expression may only have ~local mode — a local! exception's lifetime binds its region and throwing it is escape — so throw e with e: MyEx @local! fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: MyEx <: Exception with a ~local ctor, throwBang(e: MyEx @local!, sink: W @local!): Unit { throw e }.
//   2. Trigger: the throw itself, compiled.
//   3. Assert: compile must fail, scan "the object thrown must derive from" — the mode-sensitive rejection surfaces through this diagnostic.

class W {
    var n: Int64
    init(this @ ~local) { this.n = 0 }
    init(this @ local!) { exclave { this.n = 0 } }
}

class MyEx <: Exception {
    init(this @ ~local) { super("myex-c28") }
}

func throwBang(e: MyEx @local!, sink: W @local!): Unit {
    throw e
}

main(): Int64 { 0 }
