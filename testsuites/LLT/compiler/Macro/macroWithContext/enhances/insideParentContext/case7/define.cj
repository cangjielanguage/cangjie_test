// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

macro package define

import std.ast.*

public macro Outer(input: Tokens): Tokens {
    return input
}

public macro Other(input: Tokens): Tokens {
    return input
}

func InnerCheck() {
    if (insideParentContext("Outer")) {
        print("success")
    }
}

public macro Inner(input: Tokens): Tokens {
    InnerCheck()
    if (insideParentContext("Outer")) {
        return quote(1)
    }
    return quote(2)
}
