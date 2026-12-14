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
import std.io.*
import std.unittest.*
import std.unittest.testmacro.*

func probe(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: IllegalArgumentException) {
        return "IAE"
    } catch (e: FSException) {
        return "FSE"
    } catch (e: Exception) {
        return "OTHER ${e.toString()}"
    }
}

@Test
class TestFsDocContract {
    @TestCase
    func createDotIAE(): Unit {
        @Expect(probe { => Directory.create(".") }, "IAE")
    }

    @TestCase
    func createRootDriveIAE(): Unit {
        @Expect(probe { => Directory.create("C:\\") }, "IAE")
    }

    @TestCase
    func createRootSlashIAE(): Unit {
        @Expect(probe { => Directory.create("/") }, "IAE")
    }

    @TestCase
    func createNullByteIAE(): Unit {
        @Expect(probe { => Directory.create("x\u{0}y") }, "IAE")
    }
}
