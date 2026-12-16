// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE: %compiler %cmp_opt -Woff unused -o %n.%suffix %f 2>&1 | compare %f
// ASSERT: scan warning: function 'toString' is deprecated. use name() instead.
// ASSERT: scan 1 warning generated, 1 warning printed.
// ASSERT: scan interpolation_warning.cj:27:23:

class Item {}

extend Item <: ToString {
    @Deprecated["use name() instead."]
    public func toString(): String { "item" }
}

@Deprecated
func legacy(item: Item): String {
    "${item}"
}

main() {
    let item = Item()
    println("value: ${item}")
}
