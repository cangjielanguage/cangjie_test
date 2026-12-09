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

@Test
class TestStackTraceStableFields {
    @TestCase
    func stackTraceNonEmpty(): Unit {
        try {
            throw Exception("demo")
        } catch (e: Exception) {
            let st = e.getStackTrace()
            @Expect(st.size > 0, true)
            @Expect(st[0].declaringClass.size > 0, true)
            @Expect(st[0].methodName.size > 0, true)
        }
    }

    @TestCase
    func stackTraceElementFieldsPopulated(): Unit {
        try {
            throw IllegalArgumentException("boom")
        } catch (e: IllegalArgumentException) {
            let st = e.getStackTrace()
            @Expect(st.size > 0, true)
            let el = st[0]
            @Expect(el.declaringClass.size > 0, true)
            @Expect(el.methodName.size > 0, true)
        }
    }

    @TestCase
    func exceptionMessageRoundtrip(): Unit {
        try {
            throw IllegalArgumentException("boom")
        } catch (e: IllegalArgumentException) {
            @Expect(e.message, "boom")
            @Expect(e.toString().contains("IllegalArgumentException"), true)
        }
    }
}
