// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package pruning

public open class KeptClass {
    public open func keptVirtual(): Int64 { 1 }
    public func keptMethod(): Int64 { 3 }
    public static func keptStatic(): Int64 { 4 }
    public static var keptCount: Int64 = 5
    public prop keptProp: Int64 { get() { 6 } }
    public func unusedMethod(): Int64 { 2 }
}

public func keptFunction(): KeptClass { KeptClass() }

public class FrozenBox<T> {
    @Frozen
    public func frozenValue<U>(value: T, other: U): T {
        let _ = other
        return value
    }
}
