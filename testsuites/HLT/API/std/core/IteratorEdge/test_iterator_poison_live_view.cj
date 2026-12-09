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
class TestIteratorPoisonLiveView {
    @TestCase
    func exhaustedThenWrapIdempotent(): Unit {
        let a0 = [1, 2, 3].iterator()
        let _ = a0.count()
        @Expect(a0.skip(2).count(), 0)
        let a1 = [1, 2, 3].iterator()
        let _ = a1.count()
        @Expect(a1.take(2).count(), 0)
        let a2 = [1, 2, 3].iterator()
        let _ = a2.count()
        @Expect(a2.map({ v: Int64 => v * 10 }).count(), 0)
        let a3 = [1, 2, 3].iterator()
        let _ = a3.count()
        @Expect(a3.first().isNone(), true)
    }

    @TestCase
    func skipWrapperLiveView(): Unit {
        let src = [1, 2, 3, 4]
        let sk = src.iterator().skip(1)
        @Expect(sk.next().getOrThrow(), 2)
        src[2] = 99
        @Expect(sk.next().getOrThrow(), 99)
    }

    @TestCase
    func mapWrapperLiveView(): Unit {
        let src = [1, 2, 3]
        let mp = src.iterator().map({ v: Int64 => v * 10 })
        @Expect(mp.next().getOrThrow(), 10)
        src[1] = 7
        @Expect(mp.next().getOrThrow(), 70)
    }

    @TestCase
    func filterWrapperLiveView(): Unit {
        let src = [1, 8, 2, 9]
        let ft = src.iterator().filter({ v => v > 5 })
        @Expect(ft.next().getOrThrow(), 8)
        src[3] = 6
        @Expect(ft.next().getOrThrow(), 6)
    }

    @TestCase
    func doubleWrapperLiveView(): Unit {
        let src = [1, 2, 3, 4]
        let dbl = src.iterator().skip(1).map({ v: Int64 => v * 100 })
        @Expect(dbl.next().getOrThrow(), 200)
        src[2] = 5
        @Expect(dbl.next().getOrThrow(), 500)
    }

    @TestCase
    func takeWrapperLiveView(): Unit {
        let src = [1, 2, 3]
        let tk = src.iterator().take(3)
        let _ = tk.next()
        src[1] = 50
        src[2] = 60
        @Expect(d(tk), "50,60,")
    }
}
