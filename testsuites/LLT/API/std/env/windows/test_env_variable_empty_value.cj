/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// (Windows)EXEC: %compiler %cmp_opt -o %n.%suffix %f --test
// (Windows)EXEC: %run %run_opt %n.%suffix %run_args

import std.env.*
import std.process.*
import std.unittest.*
import std.unittest.testmacro.*

/*
 * Test description: On Windows, setting an environment variable to an empty
 * string removes the variable, as documented for std.env.setVariable and
 * CurrentProcess.setEnv.
 * Test API: public func std.env.setVariable(key: String, value: String): Unit
 *           public class CurrentProcess {
 *             public func setEnv(k: String, v: String): Unit
 *             public func getEnv(key: String): Option<String>
 *           }
 */
@When[os == "Windows" && backend == "cjnative"]
@Test
public class Test_env_variable_empty_value_windows {
    static const key: String = "CJ_ENV_EMPTY_VALUE_WIN"

    @TestCase
    func case_test_setVariable_empty_removes_variable(): Unit {
        setVariable(key, "hello")
        @Expect(getVariable(key), Some("hello"))
        setVariable(key, "")
        @Expect(getVariable(key), None)
        removeVariable(key)
        @Expect(getVariable(key), None)
    }

    @TestCase
    func case_test_setEnv_empty_removes_variable(): Unit {
        let cur: CurrentProcess = Process.current
        cur.setEnv(key, "hello")
        @Expect(cur.getEnv(key), Some("hello"))
        cur.setEnv(key, "")
        @Expect(cur.getEnv(key), None)
        cur.removeEnv(key)
        @Expect(cur.getEnv(key), None)
    }
}
