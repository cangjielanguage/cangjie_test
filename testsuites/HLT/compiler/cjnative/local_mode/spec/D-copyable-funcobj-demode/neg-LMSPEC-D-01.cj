/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan not able to be implemented explicitly

// neg-LMSPEC-D-01: A class explicitly implementing Copyable is rejected
// Intent: Pin that Copyable is only for value-semantics types — a class declaration with <: Copyable fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: class KC <: Copyable.
//   2. Trigger: the class declaration itself, compiled.
//   3. Assert: compile must fail, scan "not able to be implemented explicitly".

class KC <: Copyable {
    let id: Int64
    init(this @ ~local) { this.id = 1 }
}

main(): Int64 { 0 }
