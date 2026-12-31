// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package genericinit
var anchor = 5
var source = anchor + 35
extend Int64 <: Makeable {
    public static func make(): Int64 { return source }
}
class CustomMaker <: Makeable {
    public static func make(): Int64 { return source + 2 }
}
// Sema conservatively visits every implementation of a generic static call.
// Keep the unused implementation free of cycles while checking the concrete
// constructors' cross-file dependencies and runtime values below.
extend Bool <: Makeable {
    public static func make(): Int64 { return source + 4 }
}
