// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %local %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan error: function 'toString' is deprecated. full overload.
// ASSERT: scan 1 error generated, 1 error printed.
// ASSERT: scan interpolation_deprecated_overload.cj:23:35:

struct Item <: ToString {
    exclave init(this @local!) {}
    public func toString(): String { "heap" }
    public exclave func toString(this @local?): String @local! { "half" }

    @Deprecated["full overload.", strict: true]
    public exclave func toString(this @local!): String @local! { "full" }
}

main() {
    let item: Item @local! = Item()
    let text: String @local! = "${item}"
}
