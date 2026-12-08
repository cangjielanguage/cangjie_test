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

//func openat64(fd: Int32, path: String, oflag: Int32): Int32
//func isReg(path: String, mode: Int32): Bool
//oflag:O_RDONLY=0|O_RDWR=2|O_WRONLY=1|O_APPEND=|O_CLOEXEC=|O_CREAT=|O_DIRECTORY=|O_DSYNC=
//oflag:|O_EXCL=|O_NOCTTY=|O_NOFOLLOW=|O_NONBLOCK=|O_SYNC=|O_TRUNC=|O_RSYNC
//flag/mode:S_IRUSR=256|S_IWUSR=128|S_IXUSR=64|S_IRWXU=448|S_IRGRP=32|S_IWGRP=16|S_IXGRP=8|S_IRWXG=56|S_IROTH=4|S_IWOTH=2|S_IXOTH=1|S_IRWXO=7
@Test
public class Test_os_openat64_01 {
    @TestCase
    func case01(): Unit {

        var op1 = `open`("test_fj.txt", O_RDONLY)
        var opt1 = openat64(op1, "test_fj_notnull.txt", O_RSYNC)
            // Scenario: test case 1
        @Expect(opt1, -1)
        var op2 = `open`("test_fj.txt", O_RDWR)
        var opt2 = openat64(op2, "test_fj_notnull.txt", O_TRUNC)
            // Scenario: test case 2
        @Expect(opt2, -1)
        var op3 = `open`("test_fj.txt", O_WRONLY)
        var opt3 = openat64(op3, "test_fj_notnull.txt", O_SYNC)
            // Scenario: test case 3
        @Expect(opt3, -1)
        var op4 = `open`("test_fj.txt", O_APPEND)
        var opt4 = openat64(op4, "test_fj_notnull.txt", O_NONBLOCK)
            // Scenario: test case 4
        @Expect(opt4, -1)
        var op5 = `open`("test_fj.txt", O_CLOEXEC)
        var opt5 = openat64(op5, "test_fj_notnull.txt", O_NOFOLLOW)
            // Scenario: test case 5
        @Expect(opt5, -1)
        var op6 = `open`("test_fj.txt", O_CREAT)
        var opt6 = openat64(op6, "test_fj_notnull.txt", O_NOCTTY)
            // Scenario: test case 6
        @Expect(opt6, -1)
        var op7 = `open`("test_fj.txt", O_DIRECTORY)
        var opt7 = openat64(op7, "test_fj_notnull.txt", O_EXCL)
            // Scenario: test case 7
        @Expect(opt7, -1)

        var op8 = `open`("test_fj.txt", O_DSYNC)
        var opt8 = openat64(op8, "test_fj_notnull.txt", O_DSYNC)
            // Scenario: test case 8
        @Expect(opt8, -1)

        var op9 = `open`("test_fj.txt", O_EXCL)
        var opt9 = openat64(op9, "test_fj_notnull.txt", O_DIRECTORY)
            // Scenario: test case 9
        @Expect(opt9, -1)
        var op10 = `open`("test_fj.txt", O_NOCTTY)
        var opt10 = openat64(op10, "test_fj_notnull.txt", O_CREAT)
            // Scenario: test case 10
        @Expect(opt10, -1)
        var op11 = `open`("test_fj.txt", O_NOFOLLOW)
        var opt11 = openat64(op11, "test_fj_notnull.txt", O_CLOEXEC)
            // Scenario: test case 11
        @Expect(opt11, -1)
        var op12 = `open`("test_fj.txt", O_NONBLOCK)
        var opt12 = openat64(op12, "test_fj_notnull.txt", O_APPEND)
            // Scenario: test case 12
        @Expect(opt12, -1)
        var op13 = `open`("test_fj.txt", O_SYNC)
        var opt13 = openat64(op13, "test_fj_notnull.txt", O_WRONLY)
            // Scenario: test case 13
        @Expect(opt13, -1)
        var op14 = `open`("test_fj.txt", O_TRUNC)
        var opt14 = openat64(op14, "test_fj_notnull.txt", O_RDWR)
            // Scenario: test case 14
        @Expect(opt14, -1)
        var op15 = `open`("test_fj.txt", O_RSYNC)
        var opt15 = openat64(op15, "test_fj_notnull.txt", O_RDONLY)
            // Scenario: test case 15
        @Expect(opt15, -1)
    }
}
