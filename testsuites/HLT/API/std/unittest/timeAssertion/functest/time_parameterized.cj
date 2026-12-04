/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.time.*
import std.sync.*

// Used to generate the time-assertion related report
@Test
public class Test_Time_Function_Parallel {
    @BeforeAll
    public func setup_beforeall(): Unit {
        sleep(Duration.second)
    }

    @AfterAll
    private func setup_afterall(): Unit {
        sleep(Duration.second)
    }

    @BeforeEach
    static func setup_beforeeach(): Unit {
        sleep(0.5 * Duration.second)
    }

    @AfterEach
    static func setup_aftereach(): Unit {
        sleep(0.5 * Duration.second)
    }

    @TestCase[x in [ 0, 1, 2 ] 
]
    func case001(x: Int64): Unit {
        sleep(2 * Duration.second)
    }

    @TestCase
    func case002(): Unit {
        sleep(2 * Duration.second)
    }
}
