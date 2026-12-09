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
import std.convert.*

@Test
class TestF16Roundtrip {
    @TestCase
    func exhaustiveRoundtrip(): Unit {
        var fmtErr = 0
        var idemErr = 0
        var catErr = 0
        var nChecked = 0
        let fmax = Float16.Max
        for (i in 0..65536) {
            let bits = UInt16(i)
            let f = Float16.fromBits(bits)
            let s = f.toString()
            if (f != f) {
                let pf = Float16(Float64.parse(s))
                if (pf == pf) { catErr++ }
                nChecked++
                continue
            }
            if (f > fmax || f < -fmax) {
                let pf = Float16(Float64.parse(s))
                let ok = (pf > fmax && f > fmax) || (pf < -fmax && f < -fmax)
                if (!ok) { catErr++ }
                nChecked++
                continue
            }
            let fd = Float64(f)
            let p = Float64.parse(s)
            var diff = p - fd
            if (diff < 0.0) { diff = -diff }
            if (diff > 5.05e-7) { fmtErr++ }
            let pf = Float16(p)
            if (pf.toString() != s) { idemErr++ }
            nChecked++
        }
        @Expect(nChecked, 65536)
        @Expect(fmtErr, 0)
        @Expect(idemErr, 0)
        @Expect(catErr, 0)
    }
}
