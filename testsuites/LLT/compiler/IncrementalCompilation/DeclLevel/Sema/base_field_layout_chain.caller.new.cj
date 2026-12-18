// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

import std.runtime.*
main(): Unit { let s = Leaf(); gc(); println("${s.s1}:${s.s2}:${s.a}:${s.getB()}:${s.getRef()}:${s.getLeaf()}") }
