// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package p
import std.collection.ArrayList

public interface JP { func f(): Int64 }
extend ArrayList<Int64> <: JP {
    public func f(): Int64 { 1 }
}
