// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package pruning
public open class KeptClass {
    public open func keptVirtual(): Int64 { 1 }
    public func unusedMethod(): Int64 { 2 }
}
public class UnusedClass {}
public func unusedFunction(): Int64 { 3 }
public func keptFunction(): KeptClass { KeptClass() }
