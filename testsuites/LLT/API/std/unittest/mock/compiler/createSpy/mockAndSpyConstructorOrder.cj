/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// DEPENDENCE: spyConstructorOrderBase.cj
// (CJNATIVE) EXEC: %compiler %cmp_opt -Woff=all spyConstructorOrderBase.cj --mock=off %compile_lib_opt -o libbase.%middle
// (CJNATIVE) EXEC: %compiler %cmp_opt -Woff=all libbase.%middle %n.cj -o %output %cmp_utest_opt --mock=on
// (CJNATIVE) EXEC: %run %run_opt %output %run_utest_opt %run_args

import spyConstructorOrderBase.*
import std.unittest.*
import std.unittest.mock.*
import std.unittest.testmacro.*

// Different types give each case its own generated subclass.
class SpyFirst <: FieldBase {
    init() {
        super(41)
    }
}

class MockFirst <: FieldBase {
    init() {
        super(42)
    }
}

@Test
func spyThenMock(): Unit {
    let spied = spy(SpyFirst())
    // This construction used to crash after the spy was created.
    let mocked = mock<SpyFirst>()
    @Assert(!refEq(mocked, spied))
    @Assert(readRawField(spied), 41)
}

@Test
func mockThenSpy(): Unit {
    mock<MockFirst>()
    let spied = spy(MockFirst())
    // The reader is compiled without mocking, so it reads the spy's own inherited slot.
    @Assert(readRawField(spied), 42)
}
