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

import std.collection.*
import std.collection.concurrent.*
import std.unittest.*
import std.unittest.testmacro.*

class BoolHolder {
    var value = false
}

@Test
class TestChmEntryViewCallback {
    @TestCase
    func chmEntryViewCallbackPresent(): Unit {
        let chm = ConcurrentHashMap<Int64, Int64>()
        chm.add(1, 10)
        let h = BoolHolder()
        chm.entryView(1, { ev => h.value = ev.value.isSome() })
        @Expect(h.value, true)
    }

    @TestCase
    func chmEntryViewCallbackMissing(): Unit {
        let chm = ConcurrentHashMap<Int64, Int64>()
        chm.add(1, 10)
        let h = BoolHolder()
        chm.entryView(99, { ev => h.value = ev.value.isNone() })
        @Expect(h.value, true)
    }
}
