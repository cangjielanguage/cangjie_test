/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot have initializer in struct_decl with initializers that have different this locality

// neg-LMSPEC-G-02: A non-Copyable struct member initializer with mixed-mode constructors is rejected
// Intent: When the struct's constructors generate instances of different modes and the member type neither implements Copyable nor carries demode, the member cannot have an initialization expression. A regression that accepts the initializer turns this case red.
// Steps:
//   1. Declare: the initializer ban for non-Copyable members under mixed-mode constructors.
//   2. Trigger: struct S { var x: Box = Box(); init(); init(this @ local!) { exclave { } } } with Box non-Copyable; main body empty.
//   3. Assert: compile-time rejection anchored on `cannot have initializer in struct_decl with initializers that have different this locality` (compile stage).

class Box {
    var w: Int64 = 1
}

struct S {
    var x: Box = Box()
    init() { }
    init(this @ local!) { exclave { } }
}
main(): Int64 { 0 }
