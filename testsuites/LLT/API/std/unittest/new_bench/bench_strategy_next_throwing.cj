/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// EXEC-PIPE-1: %run %run_opt %output %run_utest_opt --bench --no-color | compare %f
// ASSERT: scan ERROR: 1
// ASSERT: scan next fail
// ASSERT: scan-not bench1 body

import std.unittest.*
import std.unittest.testmacro.*

class StrategyFailingNext<T> <: Iterator<T> & DataStrategy<T> & DataProvider<T> & Iterable<T> {
    StrategyFailingNext() {}

    public func provider(configuration: Configuration): DataProvider<T> {
        return this
    }

    public func provide(): Iterable<T> {
        return this
    }

    public prop isInfinite: Bool {
        get() {
            false
        }
    }

    public func next(): Option<T> {
        throw Exception("next fail")
    }
}

@Test
class FooTest {
    @Bench[x in StrategyFailingNext<Int64>()]
    func bench1(x: Int64) {
        println("bench1 body")
    }
}
