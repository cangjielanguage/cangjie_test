// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O0 -g %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 -g %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full receivers=ok\n

interface I {
    func value(): Int64
    mut func read(): Int64 { value() }
}

extend Int64 <: I {
    public func value(): Int64 { this }
}

extend Bool <: I { public func value(): Int64 { if (this) { 1 } else { 0 } } }
extend Float64 <: I { public func value(): Int64 { Int64(this) } }
extend Unit <: I { public func value(): Int64 { 3 } }

enum E { Item(Int64) }
extend E <: I {
    public func value(): Int64 { match (this) { case Item(v) => v } }
}

class Holder {
    let n: Int64 = 11
    prop number: Int64 { get() { n } }
}

var evaluations: Int64 = 0
func make(): Int64 { evaluations++; 12 }
func fromParameter(n: Int64): Int64 { n.read() }
func generic<T>(item: T): Int64 where T <: I {
    var copy = item
    copy.read()
}

func check(ok: Bool): Unit { if (!ok) { throw Exception("wrong receiver") } }

main() {
    let n: Int64 = 10
    var mutable: Int64 = 20
    const constant: Int64 = 30
    check(n.read() == 10 && (n).read() == 10 && mutable.read() == 20 && constant.read() == 30)
    check((40).read() == 40 && fromParameter(50) == 50)
    check(make().read() == 12 && evaluations == 1)
    let holder = Holder()
    check(holder.n.read() == 11 && holder.number.read() == 11)
    check(true.read() == 1 && (2.0).read() == 2 && ().read() == 3)
    let item = E.Item(6)
    check(item.read() == 6)
    check(generic(n) == 10 && generic(item) == 6)
    println("receivers=ok")
}
