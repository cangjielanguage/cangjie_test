/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// EXEC: %run %run_opt %n.%suffix %run_utest_opt %run_args --no-color | compare %f
// ASSERT: scan [ PASSED ] CASE: testOkay1
// ASSERT: scan [ PASSED ] CASE: testOkay2
// ASSERT: scan [ PASSED ] CASE: testInfinite
// ASSERT: scan [ ERROR  ] CASE: testFailing
// ASSERT: scan Test case body was never executed
// ASSERT: scan PASSED: 3, SKIPPED: 0, ERROR: 1
// ASSERT: scan FAILED: 0

import std.unittest.*
import std.unittest.testmacro.*

class EmptyInfiniteStrategy<T> <: DataStrategy<T> & DataProvider<T> {
    EmptyInfiniteStrategy() {}

    public func provider(configuration: Configuration): DataProvider<T> {
        return this
    }

    public func provide(): Iterable<T> {
        return Array<T>()
    }

    public prop isInfinite: Bool {
        get() {
            true
        }
    }
}

class OneItemInfiniteStrategy<T> <: DataStrategy<T> & DataProvider<T> {
    OneItemInfiniteStrategy(let item: T) {}

    public func provider(configuration: Configuration): DataProvider<T> {
        return this
    }

    public func provide(): Iterable<T> {
        return [item]
    }

    public prop isInfinite: Bool {
        get() {
            true
        }
    }
}

@Test
class Test_DataStrategy_Empty_Infinite {
    @TestCase
    public func testOkay1() {}

    @TestCase[x in OneItemInfiniteStrategy<Int64>(1)]
    public func testInfinite(x: Int64) {
        @Assert(x == 1)
    }

    @TestCase[x in EmptyInfiniteStrategy<Int64>()]
    public func testFailing(x: Int64) {
    }

    @TestCase
    public func testOkay2() {}
}
