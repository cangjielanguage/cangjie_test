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

// neg-LMSPEC-D-02: An enum explicitly implementing Copyable is rejected
// Intent: Pin that an enum instance has reference semantics and cannot declare Copyable, so enum E <: Copyable fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: enum E <: Copyable { Red(Int64) | Green }.
//   2. Trigger: the enum declaration itself, compiled.
//   3. Assert: compile must fail, scan "not able to be implemented explicitly".

enum E <: Copyable { Red(Int64) | Green }

main(): Int64 { 0 }
