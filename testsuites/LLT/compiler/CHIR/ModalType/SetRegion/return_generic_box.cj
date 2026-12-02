// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../../pick_defination.py
// EXEC: %compiler %local %f %dumpCHIRDebug -Woff all -o %output
// RUN-EXEC: %run %run_opt %output
// EXEC: %python pick_defination.py return_generic_box_CHIR/[0-9]*_SetMemoryRegion.chirtxt "Func @_CN7default10withRegionIG_H" | compare %f
// ASSERT: scan-1 StartRegion()
// ASSERT: scan-begin @local!& = Allocate(
// ASSERT: scan-next Unit = StartRegion()
// ASSERT: scan-begin EndRegion()
// ASSERT: scan-next @local! = Load(
// ASSERT: scan-next @local!& = Box(

interface I {
    func value(this @local?): Int64
}
struct G<T> <: I {
    let payload: T
    let n: Int64
    exclave init(this @local!, payload: T @local!, n: Int64) {
        this.payload = payload
        this.n = n
    }
    public func value(this @local?): Int64 { n }
}
struct C <: Copyable & I {
    public func value(this @local?): Int64 { 5 }
}
func sink(x: I @local!): Unit {
    if (x.value() != 5) { throw Exception("wrong local box") }
}
struct H<T> {
    let item: G<T>
    exclave init(this @local!, item: G<T> @local!) { this.item = item }
}
func withRegion<T>(x: H<T> @local!): I @local! {
    sink(C())
    return x.item
}
func cleanup<T>(x: H<T> @local!): I @local! {
    try {
        return x.item
    } finally {
        sink(C())
    }
}
func choose<T>(x: H<T> @local!, y: H<T> @local!, first: Bool): I @local? {
    sink(C())
    if (first) { x.item } else { y.item }
}
func fromLoop<T>(x: H<T> @local!): I @local! {
    sink(C())
    for (i in 0..3) {
        if (i == 1) { return x.item }
    }
    return x.item
}
func check<T>(x: H<T> @local!, expected: Int64): Bool {
    exclave {
        let a = withRegion(x)
        let b = cleanup(x)
        let c = fromLoop(x)
        let d = choose(x, x, true)
        let e = choose(x, x, false)
        a.value() == expected && b.value() == expected && c.value() == expected &&
            d.value() == expected && e.value() == expected
    }
}
main(): Int64 {
    let x: G<Int64> @local! = G<Int64>(123, 77)
    let holder: H<Int64> @local! = H<Int64>(x)
    let y: G<(Int64, Int64)> @local! = G<(Int64, Int64)>((123, 456), 89)
    let tupleHolder: H<(Int64, Int64)> @local! = H<(Int64, Int64)>(y)
    let z: G<String> @local! = G<String>("payload", 91)
    let stringHolder: H<String> @local! = H<String>(z)
    if (!check(holder, 77) || !check(tupleHolder, 89) || !check(stringHolder, 91)) { return 1 }
    0
}
