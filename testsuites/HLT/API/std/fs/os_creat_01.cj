/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: test_fj.txt test_fj_notnull.txt
// (!target_mac & !target_win) EXEC: %compiler %cmp_opt -o %output %f %cmp_utest_opt
// (!target_mac & !target_win) RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.posix.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_os_creat_01 {
    @TestCase
    func case01(): Unit {

        var op1 = creat("test_fj.txt", UInt32(O_RDONLY))
        var op2 = creat("test_fj.txt", UInt32(O_RDWR))
        var op3 = creat("test_fj.txt", UInt32(O_WRONLY))
        var op4 = creat("test_fj.txt", UInt32(O_APPEND))
        var op5 = creat("test_fj.txt", UInt32(O_CLOEXEC))
        var op6 = creat("test_fj.txt", UInt32(O_CREAT))
        var op7 = creat("test_fj.txt", UInt32(O_DIRECTORY))
        var op8 = creat("test_fj.txt", UInt32(O_DSYNC))
        var op9 = creat("test_fj.txt", UInt32(O_EXCL))
        var op10 = creat("test_fj.txt", UInt32(O_NOCTTY))
        var op11 = creat("test_fj.txt", UInt32(O_NOFOLLOW))
        var op12 = creat("test_fj.txt", UInt32(O_NONBLOCK))
        var op13 = creat("test_fj.txt", UInt32(O_SYNC))
        var op14 = creat("test_fj.txt", UInt32(O_TRUNC))
        var op15 = creat("test_fj.txt", UInt32(O_RSYNC))
            // Scenario: 创建各类权限文件，创建成功
        @Expect((op1 is Int32), true)
        @Expect((op2 is Int32), true)
        @Expect((op3 is Int32), true)
        @Expect((op4 is Int32), true)
        @Expect((op5 is Int32), true)
        @Expect((op6 is Int32), true)
        @Expect((op7 is Int32), true)
        @Expect((op8 is Int32), true)
        @Expect((op9 is Int32), true)
        @Expect((op10 is Int32), true)
        @Expect((op11 is Int32), true)
        @Expect((op12 is Int32), true)
        @Expect((op13 is Int32), true)
        @Expect((op14 is Int32), true)
        @Expect((op15 is Int32), true)
    }
}
