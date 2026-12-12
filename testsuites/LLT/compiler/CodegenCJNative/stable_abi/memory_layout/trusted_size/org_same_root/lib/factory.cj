// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package com::foo

public class Item {
    public var value: Int64 = 1
}

@Frozen
public func makeItem(): Item { Item() }
