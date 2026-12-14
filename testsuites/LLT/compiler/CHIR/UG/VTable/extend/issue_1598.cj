/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1598: 虚表实例化遗漏嵌套 extend 类型映射.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full i1=2000|i2=2000\n

interface I1<X> {
    func mapVal(a: X): Int64
}
interface I2<X> {
    func mapVal(a: X): Int64 { 1000 }
}
open class Box<T> {
    public let v: T
    public init(v: T) { this.v = v }
}
extend<X> Box<Option<X>> <: I1<X> {
    public func mapVal(a: X): Int64 { 2000 }
}
class SubBox<Y> <: Box<Option<Y>> & I2<Y> {
    public init(v: Option<Y>) { super(v) }
}
main() {
    let sub = SubBox<Int64>(Some(10))
    // The inherited concrete method implements both interfaces with this signature.
    let b1: I1<Int64> = sub
    let b2: I2<Int64> = sub
    println("i1=${b1.mapVal(1)}|i2=${b2.mapVal(1)}")
}
