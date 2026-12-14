// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

sealed abstract class Base {}
class Sub1 <: Base { public let tag: String = "hello" }
class Sub2 <: Base { public let num: Int64 = 42 }
