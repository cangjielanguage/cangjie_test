// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt -o %n.%suffix %f 2>&1 | compare %f
// ASSERT: scan error: function 'toString' is deprecated. use name() instead.
// ASSERT: scan 1 error generated, 1 error printed.
// ASSERT: scan interpolation_error.cj:22:30:

class Item {}

extend Item <: ToString {
    @Deprecated["use name() instead.", strict: true]
    public func toString(): String { "item" }
}

main() {
    let item = Item()
    println("${let x = item; x}")
}
