// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package pkgA

public const func constVal(): Int64 { 42 }

@Frozen
public func frozenVal(x: Int64): Int64 { x + 100 }

public class Sample {
    @Frozen
    public static prop value: Int64 {
        get() { 7 }
    }
}
