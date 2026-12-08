/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: test_fj.txt test_fj_notnull.txt
// (!target_win) EXEC: %compiler %cmp_opt -o %output %f %cmp_utest_opt
// (!target_win) RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
import std.posix.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_os_fchownat {
    @TestCase
    func case01(): Unit {

        var op = `open`("test_fj.txt", O_RDONLY)
            // Scenario: test case 1
        @Expect(fchownat(op, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRUSR)), Int32(-1))
        @Expect(fchownat(op, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IWUSR)), Int32(-1))
        @Expect(fchownat(op, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IXUSR)), Int32(-1))
        @Expect(fchownat(op, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRWXU)), Int32(-1))
        @Expect(fchownat(op, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRGRP)), Int32(-1))
        @Expect(fchownat(op, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IWGRP)), Int32(-1))
        @Expect(fchownat(op, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IXGRP)), Int32(-1))
        @Expect(fchownat(op, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRWXG)), Int32(-1))
        @Expect(fchownat(op, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IROTH)), Int32(-1))
        @Expect(fchownat(op, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IWOTH)), Int32(-1))
        @Expect(fchownat(op, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IXOTH)), Int32(-1))
        @Expect(fchownat(op, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRWXO)), Int32(-1))
        var op1 = `open`("test_fj1.txt", O_RDONLY)
            // Scenario: test case 2
        @Expect(fchownat(op1, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRUSR)), Int32(-1))
        @Expect(fchownat(op1, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IWUSR)), Int32(-1))
        @Expect(fchownat(op1, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IXUSR)), Int32(-1))
        @Expect(fchownat(op1, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRWXU)), Int32(-1))
        @Expect(fchownat(op1, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRGRP)), Int32(-1))
        @Expect(fchownat(op1, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IWGRP)), Int32(-1))
        @Expect(fchownat(op1, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IXGRP)), Int32(-1))
        @Expect(fchownat(op1, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRWXG)), Int32(-1))
        @Expect(fchownat(op1, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IROTH)), Int32(-1))
        @Expect(fchownat(op1, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IWOTH)), Int32(-1))
        @Expect(fchownat(op1, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IXOTH)), Int32(-1))
        @Expect(fchownat(op1, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRWXO)), Int32(-1))
        var op2 = `open`("", O_RDONLY)
            // Scenario: test case 3
        @Expect(fchownat(op2, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRUSR)), Int32(-1))
        @Expect(fchownat(op2, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IWUSR)), Int32(-1))
        @Expect(fchownat(op2, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IXUSR)), Int32(-1))
        @Expect(fchownat(op2, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRWXU)), Int32(-1))
        @Expect(fchownat(op2, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRGRP)), Int32(-1))
        @Expect(fchownat(op2, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IWGRP)), Int32(-1))
        @Expect(fchownat(op2, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IXGRP)), Int32(-1))
        @Expect(fchownat(op2, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRWXG)), Int32(-1))
        @Expect(fchownat(op2, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IROTH)), Int32(-1))
        @Expect(fchownat(op2, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IWOTH)), Int32(-1))
        @Expect(fchownat(op2, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IXOTH)), Int32(-1))
        @Expect(fchownat(op2, "test_fj.txt", UInt32(65), UInt32(65), Int32(S_IRWXO)), Int32(-1))

        var op3 = `open`("test_fj_notnull.txt", O_RDONLY)
            // Scenario: test case 4
        @Expect(fchownat(op3, "test_fj1.txt", UInt32(65), UInt32(65), Int32(S_IRUSR)), Int32(-1))
        @Expect(fchownat(op3, "test_fj1.txt", UInt32(65), UInt32(65), Int32(S_IWUSR)), Int32(-1))
        @Expect(fchownat(op3, "test_fj1.txt", UInt32(65), UInt32(65), Int32(S_IXUSR)), Int32(-1))
        @Expect(fchownat(op3, "test_fj1.txt", UInt32(65), UInt32(65), Int32(S_IRWXU)), Int32(-1))
        @Expect(fchownat(op3, "test_fj1.txt", UInt32(65), UInt32(65), Int32(S_IRGRP)), Int32(-1))
        @Expect(fchownat(op3, "test_fj1.txt", UInt32(65), UInt32(65), Int32(S_IWGRP)), Int32(-1))
        @Expect(fchownat(op3, "test_fj1.txt", UInt32(65), UInt32(65), Int32(S_IXGRP)), Int32(-1))
        @Expect(fchownat(op3, "test_fj1.txt", UInt32(65), UInt32(65), Int32(S_IRWXG)), Int32(-1))
        @Expect(fchownat(op3, "test_fj1.txt", UInt32(65), UInt32(65), Int32(S_IROTH)), Int32(-1))
        @Expect(fchownat(op3, "test_fj1.txt", UInt32(65), UInt32(65), Int32(S_IWOTH)), Int32(-1))
        @Expect(fchownat(op3, "test_fj1.txt", UInt32(65), UInt32(65), Int32(S_IXOTH)), Int32(-1))
        @Expect(fchownat(op3, "test_fj1.txt", UInt32(65), UInt32(65), Int32(S_IRWXO)), Int32(-1))
    }
}
