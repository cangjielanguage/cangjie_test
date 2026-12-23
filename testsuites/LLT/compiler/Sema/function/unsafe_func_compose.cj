// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

import std.runtime.blackBox

// The operands of `~>` are name references, unsafe functions cannot be used there.
unsafe func u(x: Int64): Int64 {
    x + 1
}

func id(x: Int64): Int64 {
    x
}

main() {
    let f1 = unsafe { id ~> u }
    let f2 = unsafe { u ~> id }
    let f3 = id ~> blackBox<Int64>
    // Calling through a pipeline is allowed.
    let r = unsafe { 41 |> u }
}

// ASSERT: scan-2 error: the unsafe function can only be called rather than as name reference
// ASSERT: scan-1 error: the intrinsic function can only be called rather than as name reference
// ASSERT: scan-1 unsafe_func_compose.cj:23:20:
// ASSERT: scan-not Internal Compiler Error
// ASSERT: scan 3 errors generated
