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

import std.fs.*
import std.unittest.*
import std.unittest.testmacro.*

func probeUnit(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

@Test
class TestFsPathEmpty {
    @TestCase
    func emptyPathConstructible(): Unit {
        let e = Path("")
        @Expect(e.isEmpty(), true)
        @Expect(e.toString(), "")
    }

    @TestCase
    func emptyPathNormalizeUsable(): Unit {
        @Expect(probeUnit { => let _ = Path("").normalize() }, "NO-THROW")
    }

    @TestCase
    func emptyPathAccessorsSafe(): Unit {
        let e = Path("")
        @Expect(probeUnit { => let _ = e.parent }, "NO-THROW")
        @Expect(probeUnit { => let _ = e.fileName }, "NO-THROW")
        @Expect(probeUnit { => let _ = e.extensionName }, "NO-THROW")
        @Expect(probeUnit { => let _ = e.isAbsolute() }, "NO-THROW")
        @Expect(probeUnit { => let _ = e.isRelative() }, "NO-THROW")
    }

    @TestCase
    func parentChainTerminatesSafe(): Unit {
        @Expect(probeUnit { => let _ = Path("./").parent.parent }, "NO-THROW")
        @Expect(probeUnit { => let _ = Path("a").parent.parent }, "NO-THROW")
    }
}
