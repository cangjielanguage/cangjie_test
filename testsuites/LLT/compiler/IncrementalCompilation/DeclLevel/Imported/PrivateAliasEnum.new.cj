// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package dep

private type T = (Int64, Int64, Int64, Int64)

public enum E { | A(T, Int64) | B }

public func makeE(): E { A((111, 222, 333, 444), 777) }
