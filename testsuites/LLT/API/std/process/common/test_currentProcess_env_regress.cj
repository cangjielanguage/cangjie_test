/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %n.%suffix %f --test
// EXEC: %run %run_opt %n.%suffix %run_args

import std.env.*
import std.process.*
import std.unittest.*
import std.unittest.testmacro.*

/*
 * Test description: Regression tests for CurrentProcess environment variable
 * mutation APIs, covering '=' in keys (injection guard). The empty-value
 * semantics differ per platform (documented) and are covered by the
 * platform-specific std.env tests under env/unix/ and env/windows/.
 * Test API: public class CurrentProcess {
 *             public func setEnv(k: String, v: String): Unit
 *             public func removeEnv(k: String): Unit
 *             public func getEnv(key: String): Option<String>
 *           }
 */
@When[backend == "cjnative"]
@Test
public class Test_currentProcess_env_regress {
    static const keyInject: String = "CJ_PROCESS_REGRESS_VICTIM"
    static const keySetInject: String = "CJ_PROCESS_REGRESS_VICTIM2"
    static const keyLeading: String = "=CJ_PROCESS_REGRESS_LEADING"
    static const keyIdem: String = "CJ_PROCESS_REGRESS_IDEMPOTENT"
    static const keyValEq: String = "CJ_PROCESS_REGRESS_VALUE_WITH_EQ"

    @TestCase
    func case_test_value_containing_equal_sign_roundtrip(): Unit {
        // A value containing '=' is legal; only the key is restricted.
        let cur: CurrentProcess = Process.current
        cur.setEnv(keyValEq, "a=b=c")
        @Expect(cur.getEnv(keyValEq), Some("a=b=c"))
        cur.removeEnv(keyValEq)
        @Expect(cur.getEnv(keyValEq), None)
    }

    @TestCase
    func case_test_removeEnv_with_equal_sign_is_rejected(): Unit {
        let cur: CurrentProcess = Process.current
        cur.setEnv(keyInject, "original")
        try {
            cur.removeEnv(keyInject + "=C:\\evil")
            @Expect(false)
        } catch (e: ProcessException) {
            @Expect(e.message.contains("Failed to remove environment variable '" + keyInject + "=C:\\evil'."))
        }
        // The victim variable must stay untouched.
        @Expect(cur.getEnv(keyInject), Some("original"))
        cur.removeEnv(keyInject)
        @Expect(cur.getEnv(keyInject), None)
    }

    @TestCase
    func case_test_setEnv_with_equal_sign_is_rejected(): Unit {
        let cur: CurrentProcess = Process.current
        cur.setEnv(keySetInject, "original")
        try {
            cur.setEnv(keySetInject + "=C:\\evil", "value")
            @Expect(false)
        } catch (e: ProcessException) {
            @Expect(e.message.contains("Failed to set environment variable '" + keySetInject + "=C:\\evil'."))
        }
        @Expect(cur.getEnv(keySetInject), Some("original"))
        cur.removeEnv(keySetInject)
        @Expect(cur.getEnv(keySetInject), None)
    }

    @TestCase
    func case_test_leading_equal_sign_key_is_rejected(): Unit {
        let cur: CurrentProcess = Process.current
        try {
            cur.setEnv(keyLeading, "v")
            @Expect(false)
        } catch (e: ProcessException) {
            @Expect(e.message.contains("Failed to set environment variable '" + keyLeading + "'."))
        }
        try {
            cur.removeEnv(keyLeading)
            @Expect(false)
        } catch (e: ProcessException) {
            @Expect(e.message.contains("Failed to remove environment variable '" + keyLeading + "'."))
        }
    }

    @TestCase
    func case_test_removeEnv_idempotent(): Unit {
        let cur: CurrentProcess = Process.current
        cur.removeEnv(keyIdem)
        @Expect(cur.getEnv(keyIdem), None)
        cur.removeEnv(keyIdem)
        @Expect(cur.getEnv(keyIdem), None)
    }

    @TestCase
    func case_test_empty_key_is_rejected(): Unit {
        let cur: CurrentProcess = Process.current
        try {
            cur.setEnv("", "v")
            @Expect(false)
        } catch (e: ProcessException) {
            @Expect(e.message.contains("Failed to set environment variable ''."))
        }
        try {
            cur.removeEnv("")
            @Expect(false)
        } catch (e: ProcessException) {
            @Expect(e.message.contains("Failed to remove environment variable ''."))
        }
    }
}
