/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode -o %output %f --mock=off %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

func transferArrayToCallerRegion(seed: Int64): Array<Int64> @local! {
    exclave {
        let result: Array<Int64> @local! = [seed, seed + 1, seed + 2]
        result
    }
}

// iterator()/next() on @local! arrays are provided by the std library;
// Option @local! has no cross-mode comparison overload, so the payload walk
// collapses to a plain failure code the caller can assert on.
func probeLocalIterator(a: Array<Int64> @local!, expected: Array<Int64> @local!): Int64 {
    exclave {
        let it: Iterator<Int64> @local! = a.iterator()
        var index: Int64 = 0
        var failure: Int64 = 0
        var running: Bool = true
        while (running) {
            match (it.next()) {
                case Some(v) =>
                    if (index >= expected.size || v != expected[index]) { failure = 1 }
                    index += 1
                case None =>
                    running = false
            }
        }
        if (index != expected.size) { failure = 2 }
        failure
    }
}

@Test
class Test_h06_exclave_region_transfer {
    // h06: an array transferred out of an exclave block lands in the caller
    // region and stays mutable there
    @TestCase
    func exclaveTransferElements(): Unit {
        let transferred: Array<Int64> @local! = transferArrayToCallerRegion(40)
        transferred[2] = 99
        @Expect(transferred.size == 3, true)
        @Expect(transferred[0] == 40, true)
        @Expect(transferred[1] == 41, true)
        @Expect(transferred[2] == 99, true)
    }

    // h06: iterator()/next() walks the transferred local array in order
    @TestCase
    func localIteratorPayload(): Unit {
        let transferred: Array<Int64> @local! = transferArrayToCallerRegion(40)
        transferred[2] = 99
        let expectedIterated: Array<Int64> @local! = [40, 41, 99]
        @Expect(probeLocalIterator(transferred, expectedIterated), 0)
    }
}
