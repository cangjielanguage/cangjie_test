/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class Test_ResolveFormsPorted {

    let rejected = [
        "localhost:80", "1.2.3.4:80", "example.com:80", "localhost:99999",
        "LOCALHOST:80", "[::1]", "", "  localhost", "localhost  ",
        "localhost/", "localhost\\80", "localhost;80"
    ]

    @TestCase[f in rejected]
    func case_combined_forms_rejected(f: String): Unit {
        let r = IPAddress.resolve(f)
        @Expect(r.size == 0)
    }

    @TestCase
    func case_bare_literal_control(): Unit {
        let r = IPAddress.resolve("::1")
        @Expect(r.size == 1)
        @Expect(r[0].toString() == "::1")
    }
}
