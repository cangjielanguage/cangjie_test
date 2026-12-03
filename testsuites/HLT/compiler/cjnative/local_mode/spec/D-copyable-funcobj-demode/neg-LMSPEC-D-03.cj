/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan of non copy type

// neg-LMSPEC-D-03: A struct with a non-Copyable member cannot implement Copyable
// Intent: Pin that Copyable eligibility is judged from the definition — a struct holding a class-typed field fails to declare <: Copyable; acceptance turns this case red.
// Steps:
//   1. Declare: class KC, struct S3 <: Copyable with let k: KC.
//   2. Trigger: the struct declaration itself, compiled.
//   3. Assert: compile must fail, scan "of non copy type".

class KC {
    let id: Int64
    init(this @ ~local) { this.id = 1 }
}

struct S3 <: Copyable {          // the KC member is not Copyable, so S3 cannot be a copy type
    let k: KC
    init(this @ ~local, k: KC) { this.k = k }
}

main(): Int64 { 0 }
