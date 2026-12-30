// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package dep

import p2.Foo

public enum E { | A(Foo, Int64) | B }

public func makeE(): E { A(Foo(), 777) }
