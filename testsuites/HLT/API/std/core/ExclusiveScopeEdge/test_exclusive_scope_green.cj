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
class TestExclusiveScopeGreen {
    @TestCase
    func plainValueReturn(): Unit {
        @Expect(exclusiveScope<Int64> { => return 42 }, 42)
    }

    @TestCase
    func nestedScope(): Unit {
        let r = exclusiveScope<Int64> { =>
            return exclusiveScope<Int64> { => return 9 }
        }
        @Expect(r, 9)
    }

    @TestCase
    func spawnInsideScope(): Unit {
        let r = exclusiveScope<Int64> { =>
            let f = spawn { => return 5 }
            return f.get()
        }
        @Expect(r, 5)
    }
}
