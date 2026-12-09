/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.unittest.*
import std.unittest.testmacro.*

func opStr(v: String): String { return v }
func opI64(v: Int64): Int64 { return v }

struct Pt <: Hashable & Equatable<Pt> {
    let x: Int64
    let y: Int64
    init(x: Int64, y: Int64) { this.x = x; this.y = y }
    public func hashCode(): Int64 {
        var h = DefaultHasher()
        h.write(this.x)
        h.write(this.y)
        return h.finish()
    }
    public operator func ==(that: Pt): Bool { return this.x == that.x && this.y == that.y }
    public operator func !=(that: Pt): Bool { return this.x != that.x || this.y != that.y }
}

@Test
class TestHashSemantics {
    @TestCase
    func crossRunDeterministicBaseline(): Unit {
        @Expect(opStr("").hashCode(), 2302960717771869484)
        @Expect(opStr("中").hashCode(), -4874336791135412234)
    }

    @TestCase
    func int64HashIsIdentity(): Unit {
        @Expect(opI64(42).hashCode(), 42)
        @Expect(opI64(0).hashCode(), 0)
        @Expect(opI64(-9223372036854775808).hashCode(), -9223372036854775808)
        @Expect(opI64(1).hashCode(), 1)
    }

    @TestCase
    func negZeroEqualsHashCodeContract(): Unit {
        let nzero = -0.0
        let pzero = 0.0
        @Expect(nzero == pzero, true)
        @Expect(nzero.hashCode(), pzero.hashCode())
        @Expect(Float64.NaN.hashCode() == Float64.NaN.hashCode(), true)
    }

    @TestCase
    func customTypeContract(): Unit {
        let p1 = Pt(1, 2)
        let p2 = Pt(1, 2)
        @Expect(p1 == p2, true)
        @Expect(p1.hashCode(), p2.hashCode())
    }

    @TestCase
    func defaultHasherDeterministic(): Unit {
        var h1 = DefaultHasher()
        h1.write(1i64)
        h1.write(2i64)
        let f1 = h1.finish()
        var h2 = DefaultHasher()
        h2.write(1i64)
        h2.write(2i64)
        @Expect(f1, h2.finish())
        var h3 = DefaultHasher()
        h3.write(2i64)
        h3.write(1i64)
        @Expect(f1 == h3.finish(), false)
    }

    @TestCase
    func hasherResetToZero(): Unit {
        var h5 = DefaultHasher(res: 7)
        h5.write(1i64)
        let f5 = h5.finish()
        h5.reset()
        h5.write(1i64)
        let f5b = h5.finish()
        var h6 = DefaultHasher(res: 0)
        h6.write(1i64)
        @Expect(f5b, h6.finish())
        @Expect(f5 == f5b, false)
    }
}
