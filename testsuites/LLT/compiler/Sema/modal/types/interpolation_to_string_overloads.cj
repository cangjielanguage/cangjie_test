// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local --cfg="full=yes" %f -o %output
// EXEC: %run %output
// EXEC: %compiler %local --cfg="full=no" %f -o %output
// EXEC: %run %output

struct Item <: ToString {
    init() {}
    exclave init(this @local!) {}

    public func toString(): String { "heap" }

    // Put the compatible overload first so declaration order cannot hide a wrong choice.
    public exclave func toString(this @local?): String @local! { "half" }

    @When[full == "yes"]
    public exclave func toString(this @local!): String @local! { "full" }
}

main(): Int64 {
    let heap = Item()
    if ("${heap}" != "heap") { return 1 }

    let item: Item @local! = Item()
    let text: String @local! = "${item}"
    @When[full == "yes"]
    let expected = "full"
    @When[full == "no"]
    let expected = "half"
    if (text != expected) { return 2 }
    if (text != item.toString()) { return 3 }
    0
}
