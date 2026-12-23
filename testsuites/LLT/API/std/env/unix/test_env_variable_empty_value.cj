/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// (Unix)EXEC: %compiler %cmp_opt -o %n.%suffix %f --test
// (Unix)EXEC: %run %run_opt %n.%suffix %run_args

import std.env.*
import std.process.*
import std.unittest.*
import std.unittest.testmacro.*

/*
 * Test description: On Unix, setting an environment variable to an empty string
 * keeps the variable with an empty value (POSIX setenv semantics), which is
 * distinct from removing it. Covers both std.env.setVariable and
 * CurrentProcess.setEnv.
 * Test API: public func std.env.setVariable(key: String, value: String): Unit
 *           public class CurrentProcess {
 *             public func setEnv(k: String, v: String): Unit
 *             public func getEnv(key: String): Option<String>
 *           }
 */
@When[os != "Windows" && backend == "cjnative"]
@Test
public class Test_env_variable_empty_value_unix {
    static const key: String = "CJ_ENV_EMPTY_VALUE_UNIX"
    static const keyProcess: String = "CJ_ENV_EMPTY_VALUE_UNIX_PROC"

    @TestCase
    func case_test_setVariable_empty_keeps_variable_with_empty_value(): Unit {
        setVariable(key, "hello")
        @Expect(getVariable(key), Some("hello"))
        setVariable(key, "")
        @Expect(getVariable(key), Some(""))
        removeVariable(key)
        @Expect(getVariable(key), None)
    }

    @TestCase
    func case_test_setEnv_empty_keeps_variable_with_empty_value(): Unit {
        let cur: CurrentProcess = Process.current
        cur.setEnv(keyProcess, "hello")
        @Expect(cur.getEnv(keyProcess), Some("hello"))
        cur.setEnv(keyProcess, "")
        @Expect(cur.getEnv(keyProcess), Some(""))
        cur.removeEnv(keyProcess)
        @Expect(cur.getEnv(keyProcess), None)
    }
}
