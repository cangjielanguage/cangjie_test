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
import std.unittest.*
import std.unittest.testmacro.*

/*
 * Test description: Regression tests for environment variable mutation APIs,
 * covering '=' in keys (injection guard), empty keys and idempotent removal.
 * The empty-value semantics differ per platform (documented) and are covered by
 * the platform-specific tests under unix/ and windows/.
 * Test API: public func std.env.setVariable(key: String, value: String): Unit
 *           public func std.env.removeVariable(key: String): Unit
 *           public func std.env.getVariable(key: String): ?String
 */
@Test
public class Test_env_variable_regress {
    static const keyInject: String = "CJ_ENV_REGRESS_INJECT"
    static const keySetInject: String = "CJ_ENV_REGRESS_SET_INJECT"
    static const keyLeading: String = "=CJ_ENV_REGRESS_LEADING"
    static const keyIdem: String = "CJ_ENV_REGRESS_IDEMPOTENT"
    static const keyValEq: String = "CJ_ENV_REGRESS_VALUE_WITH_EQ"

    @TestCase
    func case_test_value_containing_equal_sign_roundtrip(): Unit {
        // A value containing '=' is legal; only the key is restricted.
        setVariable(keyValEq, "a=b=c")
        @Expect(getVariable(keyValEq), Some("a=b=c"))
        removeVariable(keyValEq)
        @Expect(getVariable(keyValEq), None)
    }

    @TestCase
    func case_test_removeVariable_with_equal_sign_is_rejected(): Unit {
        setVariable(keyInject, "original")
        try {
            removeVariable(keyInject + "=C:\\evil")
            @Expect(false)
        } catch (e: EnvException) {
            @Expect(e.message.contains("Failed to remove variable '" + keyInject + "=C:\\evil'."))
        }
        // The victim variable must stay untouched.
        @Expect(getVariable(keyInject), Some("original"))
        removeVariable(keyInject)
        @Expect(getVariable(keyInject), None)
    }

    @TestCase
    func case_test_setVariable_with_equal_sign_is_rejected(): Unit {
        setVariable(keySetInject, "original")
        try {
            setVariable(keySetInject + "=C:\\evil", "value")
            @Expect(false)
        } catch (e: EnvException) {
            @Expect(e.message.contains("Failed to set variable '" + keySetInject + "=C:\\evil'."))
        }
        @Expect(getVariable(keySetInject), Some("original"))
        removeVariable(keySetInject)
        @Expect(getVariable(keySetInject), None)
    }

    @TestCase
    func case_test_leading_equal_sign_key_is_rejected(): Unit {
        try {
            setVariable(keyLeading, "v")
            @Expect(false)
        } catch (e: EnvException) {
            @Expect(e.message.contains("Failed to set variable '" + keyLeading + "'."))
        }
        try {
            removeVariable(keyLeading)
            @Expect(false)
        } catch (e: EnvException) {
            @Expect(e.message.contains("Failed to remove variable '" + keyLeading + "'."))
        }
    }

    @TestCase
    func case_test_removeVariable_idempotent(): Unit {
        removeVariable(keyIdem)
        @Expect(getVariable(keyIdem), None)
        removeVariable(keyIdem)
        @Expect(getVariable(keyIdem), None)
    }

    @TestCase
    func case_test_empty_key_is_rejected(): Unit {
        try {
            setVariable("", "v")
            @Expect(false)
        } catch (e: EnvException) {
            @Expect(e.message.contains("Failed to set variable ''."))
        }
        try {
            removeVariable("")
            @Expect(false)
        } catch (e: EnvException) {
            @Expect(e.message.contains("Failed to remove variable ''."))
        }
    }
}
