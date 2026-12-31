// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package transitiveinit
var anchor = 5
var source = anchor + 35
extend Int64 <: M { public static func make(): Int64 { source } }
