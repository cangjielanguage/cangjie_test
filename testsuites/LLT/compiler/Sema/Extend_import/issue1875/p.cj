// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package p

public interface IP { prop g: Int64 }
extend Int64 <: IP {
    public prop g: Int64 { get() { 1 } }
}
