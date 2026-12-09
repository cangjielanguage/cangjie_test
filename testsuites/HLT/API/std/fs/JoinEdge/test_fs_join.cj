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
import std.collection.*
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

func eqSep(a: String, b: String): Bool {
    let arr = ArrayList<UInt8>()
    for (ch in a) {
        if (ch == 92) { arr.add(47) } else if (ch == 47) { arr.add(92) } else { arr.add(ch) }
    }
    return a == b || String.fromUtf8(arr.toArray()) == b
}

@When[os == "Windows"]
@Test
class TestFsJoin {
    @TestCase
    func joinBasicForms(): Unit {
        @Expect(eqSep(Path("a/b").join(Path("c")).toString(), "a/b\\c"), true)
        @Expect(eqSep(Path("a").join("b/c").toString(), "a\\b/c"), true)
    }

    @TestCase
    func joinTrailingSepBaseDedup(): Unit {
        @Expect(eqSep(Path("a/").join("b").toString(), "a/b"), true)
    }

    @TestCase
    func joinDoesNotResolveDotDot(): Unit {
        @Expect(eqSep(Path("a/b").join("../x").toString(), "a/b\\../x"), true)
    }

    @TestCase
    func joinAbsoluteArgThrows(): Unit {
        @Expect(probeUnit { => let _ = Path("a/b").join(Path("/abs")) }.contains("FSException"), true)
        @Expect(probeUnit { => let _ = Path("a/b").join(Path("c:\\abs")) }.contains("FSException"), true)
    }

    @TestCase
    func joinDriveRelativeSepInsertionPinned(): Unit {
        @Expect(eqSep(Path("c:").join("x").toString(), "c:\\x"), true)
        @Expect(eqSep(Path("c:a").join("b").toString(), "c:a\\b"), true)
    }

    @TestCase
    func joinEmptyBaseThrows(): Unit {
        @Expect(probeUnit { => let _ = Path("").join("x") }.contains("IllegalArgumentException"), true)
    }
}
