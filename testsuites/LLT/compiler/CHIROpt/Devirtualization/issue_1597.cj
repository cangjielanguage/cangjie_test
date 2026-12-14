/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1597: 去虚化忽略未解析的虚表候选.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full P03=62:93\n

public interface IA<T> {
    func fa<U>(x: T, y: U): Int64 { 10 + fb<U>(x, y) }
    func fb<U>(x: T, y: U): Int64 { 5 }
}
public interface IB<T> <: IA<T> {
    func fc<U>(x: T, y: U): Int64 { fa<U>(x, y) * 2 }
}
public class Wrap<T> {
    public let v: T
    public init(v: T) { this.v = v }
}
extend<T> Wrap<Wrap<T>> <: IB<T> {
    public func fb<U>(x: T, y: U): Int64 { 21 }
}
extend Wrap<Wrap<Int64>> {
    public func localOnly(): Int64 { this.fc<String>(1, "a") }
}
func callThroughIface<T>(obj: IB<T>, x: T): Int64 {
    obj.fc<Bool>(x, true) + obj.fa<Int64>(x, 9)
}
main() {
    let w = Wrap<Wrap<Int64>>(Wrap<Int64>(7))
    println("P03=${w.localOnly()}:${callThroughIface<Int64>(w, 3)}")
}
