// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package pkga

class Hidden {
    public var v: Int64 = 9
}

struct S {
    public var v: Int64 = 12
}

public class Pub {
    public init() {}
    public var v: Int64 = 1
}

type PublicAlias = Pub
