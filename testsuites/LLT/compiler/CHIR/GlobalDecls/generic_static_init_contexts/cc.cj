// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package cacheddeps
var secondAnchor = 5
var secondSource = secondAnchor + 35
struct Second <: M {
    public static func make(): Int64 { secondSource }
}
func ordinaryHelper(): Int64 { secondSource + 1 }
