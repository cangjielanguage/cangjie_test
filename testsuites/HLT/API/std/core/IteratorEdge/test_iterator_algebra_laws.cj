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

func d(it: Iterator<Int64>): String {
    return it.fold("", { acc, v => acc + "${v}," })
}

@Test
class TestIteratorAlgebraLaws {
    let src: Array<Int64> = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]

    @TestCase
    func skipTakeCompositionCommutes(): Unit {
        for (a in 0..7) {
            for (b in 0..7) {
                let left = d(src.iterator().skip(a).take(b))
                let right = d(src.iterator().take(a + b).skip(a))
                @Expect(left, right)
            }
        }
    }

    @TestCase
    func skipCompositionLaw(): Unit {
        for (a in 0..7) {
            for (b in 0..7) {
                @Expect(d(src.iterator().skip(a).skip(b)), d(src.iterator().skip(a + b)))
            }
        }
    }

    @TestCase
    func takeCompositionLaw(): Unit {
        for (a in 0..7) {
            for (b in 0..7) {
                let m = if (a < b) { a } else { b }
                @Expect(d(src.iterator().take(a).take(b)), d(src.iterator().take(m)))
            }
        }
    }

    @TestCase
    func stepIsometricSamplingOracle(): Unit {
        for (a in 0..5) {
            for (s in 1..4) {
                var oracle = ""
                for (i in a..10) {
                    if ((i - a) % s == 0) { oracle = oracle + "${src[i]}," }
                }
                @Expect(d(src.iterator().skip(a).step(s)), oracle)
            }
        }
    }

    @TestCase
    func mapFusionLaw(): Unit {
        @Expect(d(src.iterator().map({ x: Int64 => x * 3 }).map({ x: Int64 => x + 7 })),
            d(src.iterator().map({ x: Int64 => x * 3 + 7 })))
    }

    @TestCase
    func filterCompositionLaw(): Unit {
        @Expect(d(src.iterator().filter({ x => x > 2 }).filter({ x => x < 7 })),
            d(src.iterator().filter({ x => x > 2 && x < 7 })))
        @Expect("${src.iterator().map({ x: Int64 => x * 3 }).fold(0, { acc, v => acc + v })}",
            "${src.iterator().fold(0, { acc, v => acc + v * 3 })}")
    }

    @TestCase
    func enumerateSkipRestartLaw(): Unit {
        for (a in 0..6) {
            var oracle = ""
            var idx = 0
            for (i in a..10) {
                oracle = oracle + "(${idx},${src[i]}),"
                idx += 1
            }
            @Expect(src.iterator().skip(a).enumerate().fold("", { acc, p => acc + "(${p[0]},${p[1]})," }), oracle)
        }
    }

    @TestCase
    func intersperseZipConcatCountLaws(): Unit {
        for (n in 0..8) {
            let part = Array<Int64>(n, { i => i })
            let expected = if (n == 0) { 0 } else { 2 * n - 1 }
            @Expect(part.iterator().intersperse(100).count(), expected)
        }
        for (a in 0..7) {
            for (b in 0..7) {
                let za = Array<Int64>(a, { i => i })
                let zb = Array<Int64>(b, { i => i })
                let zmin = if (a < b) { a } else { b }
                @Expect(za.iterator().zip(zb.iterator()).count(), zmin)
                @Expect(za.iterator().concat(zb.iterator()).count(), a + b)
            }
        }
    }

    @TestCase
    func filterMapDecompositionLaw(): Unit {
        @Expect(d(src.iterator().filterMap({ x: Int64 => if (x % 2 == 0) { Some(x * 10) } else { None<Int64> } })),
            d(src.iterator().filter({ x => x % 2 == 0 }).map({ x: Int64 => x * 10 })))
    }

    @TestCase
    func identityLawsAndCountClosure(): Unit {
        let base = d(src.iterator())
        @Expect(d(src.iterator().skip(0)), base)
        @Expect(d(src.iterator().take(100)), base)
        @Expect(d(src.iterator().step(1)), base)
        for (a in 0..7) {
            for (b in 0..7) {
                let rest = if (10 - a > 0) { 10 - a } else { 0 }
                let takeN = if (b < rest) { b } else { rest }
                let expected = if (takeN > 0) { takeN } else { 0 }
                @Expect(src.iterator().skip(a).take(b).count(), expected)
            }
        }
    }

    @TestCase
    func atEqualsSkipFirst(): Unit {
        for (k in 0..11) {
            @Expect("${src.iterator().at(k)}", "${src.iterator().skip(k).first()}")
        }
    }
}
