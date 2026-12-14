/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// EXEC-PIPE-1: %run %run_opt %output %run_utest_opt --bench --no-color | compare %f
// ASSERT: scan bench1 body
// ASSERT: scan ERROR: 1
// ASSERT: scan next fail

import std.unittest.*
import std.unittest.testmacro.*
import std.time.*

class OneItemThenFailingStrategy<T> <: Iterator<T> & DataStrategy<T> & DataProvider<T> & Iterable<T> {
    private var provided = false

    OneItemThenFailingStrategy(let item: T) {}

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
        if (!provided) {
            provided = true
            return Some(item)
        }
        throw Exception("next fail")
    }
}

@Test
@Configure[minDuration: Duration.millisecond * 100, warmup: 0, batchSize: 1]
class FooTest {
    @Bench[x in OneItemThenFailingStrategy<Int64>(1)]
    func bench1(x: Int64) {
        println("bench1 body")
    }
}
