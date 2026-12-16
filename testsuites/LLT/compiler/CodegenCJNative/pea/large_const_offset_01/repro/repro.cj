// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package repro

public class Box {
    public var value: Int64
    public init(v: Int64) { value = v }
}

public var escapedBox: ?Box = None

public func trigger(args: Array<String>): Unit {
    let keep: ?Box = Box(42)
    let other: ?Box = Box(99)
    let a = Array<?Box>(536870913, repeat: None)
    if (args.size >= 0) {
        a[0] = keep
        // 16 + 536870912 * 8 = 2^32 + 16
        a[536870912] = other
    }
    escapedBox = a[0]
}
