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
public class Test_os_faccessat {
    @TestCase
    func case01(): Unit {

        var op = `open`("test_fj.txt", O_NOCTTY)
            // Scenario: test case 1
        @Expect(faccessat(op, "test_fj.txt", Int32(S_IRUSR), Int32(S_IRUSR)), Int32(-1))
        @Expect(faccessat(op, "test_fj.txt", Int32(S_IWUSR), Int32(S_IWUSR)), Int32(-1))
        @Expect(faccessat(op, "test_fj.txt", Int32(S_IXUSR), Int32(S_IXUSR)), Int32(-1))
        @Expect(faccessat(op, "test_fj.txt", Int32(S_IRWXU), Int32(S_IRWXU)), Int32(-1))
        @Expect(faccessat(op, "test_fj.txt", Int32(S_IRGRP), Int32(S_IRGRP)), Int32(-1))
        @Expect(faccessat(op, "test_fj.txt", Int32(S_IWGRP), Int32(S_IWGRP)), Int32(-1))
        @Expect(faccessat(op, "test_fj.txt", Int32(S_IXGRP), Int32(S_IXGRP)), Int32(-1))
        @Expect(faccessat(op, "test_fj.txt", Int32(S_IWUSR), Int32(S_IWUSR)), Int32(-1))
        @Expect(faccessat(op, "test_fj.txt", Int32(S_IRWXG), Int32(S_IRWXG)), Int32(-1))
        @Expect(faccessat(op, "test_fj.txt", Int32(S_IWOTH), Int32(S_IWOTH)), Int32(-1))
        @Expect(faccessat(op, "test_fj.txt", Int32(S_IXOTH), Int32(S_IXOTH)), Int32(-1))
        @Expect(faccessat(op, "test_fj.txt", Int32(S_IRWXO), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op, "test_fj.txt", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op, "test_fj.txt", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op, "", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
        var op1 = `open`("", O_RDONLY)
            // Scenario: test case 2
        @Expect(faccessat(op1, "test_fj.txt", Int32(S_IRUSR), Int32(S_IRUSR)), Int32(-1))
        @Expect(faccessat(op1, "test_fj.txt", Int32(S_IWUSR), Int32(S_IWUSR)), Int32(-1))
        @Expect(faccessat(op1, "test_fj.txt", Int32(S_IXUSR), Int32(S_IXUSR)), Int32(-1))
        @Expect(faccessat(op1, "test_fj.txt", Int32(S_IRWXU), Int32(S_IRWXU)), Int32(-1))
        @Expect(faccessat(op1, "test_fj.txt", Int32(S_IRGRP), Int32(S_IRGRP)), Int32(-1))
        @Expect(faccessat(op1, "test_fj.txt", Int32(S_IWGRP), Int32(S_IWGRP)), Int32(-1))
        @Expect(faccessat(op1, "test_fj.txt", Int32(S_IXGRP), Int32(S_IXGRP)), Int32(-1))
        @Expect(faccessat(op1, "test_fj.txt", Int32(S_IWUSR), Int32(S_IWUSR)), Int32(-1))
        @Expect(faccessat(op1, "test_fj.txt", Int32(S_IRWXG), Int32(S_IRWXG)), Int32(-1))
        @Expect(faccessat(op1, "test_fj.txt", Int32(S_IWOTH), Int32(S_IWOTH)), Int32(-1))
        @Expect(faccessat(op1, "test_fj.txt", Int32(S_IXOTH), Int32(S_IXOTH)), Int32(-1))
        @Expect(faccessat(op1, "test_fj.txt", Int32(S_IRWXO), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op1, "test_fj.txt", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op1, "test_fj.txt", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op1, "", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
        var op2 = `open`("test_fj_notnull.txt", O_TRUNC)
            // Scenario: test case 3
        @Expect(faccessat(op2, "test_fj_notnull.txt", Int32(S_IRUSR), Int32(S_IRUSR)), Int32(-1))
        @Expect(faccessat(op2, "test_fj_notnull.txt", Int32(S_IWUSR), Int32(S_IWUSR)), Int32(-1))
        @Expect(faccessat(op2, "test_fj_notnull.txt", Int32(S_IXUSR), Int32(S_IXUSR)), Int32(-1))
        @Expect(faccessat(op2, "test_fj_notnull.txt", Int32(S_IRWXU), Int32(S_IRWXU)), Int32(-1))
        @Expect(faccessat(op2, "test_fj_notnull.txt", Int32(S_IRGRP), Int32(S_IRGRP)), Int32(-1))
        @Expect(faccessat(op2, "test_fj_notnull.txt", Int32(S_IWGRP), Int32(S_IWGRP)), Int32(-1))
        @Expect(faccessat(op2, "test_fj_notnull.txt", Int32(S_IXGRP), Int32(S_IXGRP)), Int32(-1))
        @Expect(faccessat(op2, "test_fj_notnull.txt", Int32(S_IWUSR), Int32(S_IWUSR)), Int32(-1))
        @Expect(faccessat(op2, "test_fj_notnull.txt", Int32(S_IRWXG), Int32(S_IRWXG)), Int32(-1))
        @Expect(faccessat(op2, "test_fj_notnull.txt", Int32(S_IWOTH), Int32(S_IWOTH)), Int32(-1))
        @Expect(faccessat(op2, "test_fj_notnull.txt", Int32(S_IXOTH), Int32(S_IXOTH)), Int32(-1))
        @Expect(faccessat(op2, "test_fj_notnull.txt", Int32(S_IRWXO), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op2, "test_fj_notnull.txt", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op2, "test_fj_notnull.txt", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op2, "", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
        var op3 = `open`("test_fj1.txt", O_TRUNC)
            // Scenario: test case 4
        @Expect(faccessat(op3, "test_fj_notnull.txt", Int32(S_IRUSR), Int32(S_IRUSR)), Int32(-1))
        @Expect(faccessat(op3, "test_fj_notnull.txt", Int32(S_IWUSR), Int32(S_IWUSR)), Int32(-1))
        @Expect(faccessat(op3, "test_fj_notnull.txt", Int32(S_IXUSR), Int32(S_IXUSR)), Int32(-1))
        @Expect(faccessat(op3, "test_fj_notnull.txt", Int32(S_IRWXU), Int32(S_IRWXU)), Int32(-1))
        @Expect(faccessat(op3, "test_fj_notnull.txt", Int32(S_IRGRP), Int32(S_IRGRP)), Int32(-1))
        @Expect(faccessat(op3, "test_fj_notnull.txt", Int32(S_IWGRP), Int32(S_IWGRP)), Int32(-1))
        @Expect(faccessat(op3, "test_fj_notnull.txt", Int32(S_IXGRP), Int32(S_IXGRP)), Int32(-1))
        @Expect(faccessat(op3, "test_fj_notnull.txt", Int32(S_IWUSR), Int32(S_IWUSR)), Int32(-1))
        @Expect(faccessat(op3, "test_fj_notnull.txt", Int32(S_IRWXG), Int32(S_IRWXG)), Int32(-1))
        @Expect(faccessat(op3, "test_fj_notnull.txt", Int32(S_IWOTH), Int32(S_IWOTH)), Int32(-1))
        @Expect(faccessat(op3, "test_fj_notnull.txt", Int32(S_IXOTH), Int32(S_IXOTH)), Int32(-1))
        @Expect(faccessat(op3, "test_fj_notnull.txt", Int32(S_IRWXO), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op3, "test_fj_notnull.txt", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op3, "test_fj_notnull.txt", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op3, "", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
        var op4 = `open`("test_fj_notnull.txt", O_TRUNC)
            // Scenario: test case 5
        @Expect(faccessat(op4, "test_fj1.txt", Int32(S_IRUSR), Int32(S_IRUSR)), Int32(-1))
        @Expect(faccessat(op4, "test_fj1.txt", Int32(S_IWUSR), Int32(S_IWUSR)), Int32(-1))
        @Expect(faccessat(op4, "test_fj1.txt", Int32(S_IXUSR), Int32(S_IXUSR)), Int32(-1))
        @Expect(faccessat(op4, "test_fj1.txt", Int32(S_IRWXU), Int32(S_IRWXU)), Int32(-1))
        @Expect(faccessat(op4, "test_fj1.txt", Int32(S_IRGRP), Int32(S_IRGRP)), Int32(-1))
        @Expect(faccessat(op4, "test_fj1.txt", Int32(S_IWGRP), Int32(S_IWGRP)), Int32(-1))
        @Expect(faccessat(op4, "test_fj1.txt", Int32(S_IXGRP), Int32(S_IXGRP)), Int32(-1))
        @Expect(faccessat(op4, "test_fj1.txt", Int32(S_IWUSR), Int32(S_IWUSR)), Int32(-1))
        @Expect(faccessat(op4, "test_fj1.txt", Int32(S_IRWXG), Int32(S_IRWXG)), Int32(-1))
        @Expect(faccessat(op4, "test_fj1.txt", Int32(S_IWOTH), Int32(S_IWOTH)), Int32(-1))
        @Expect(faccessat(op4, "test_fj1.txt", Int32(S_IXOTH), Int32(S_IXOTH)), Int32(-1))
        @Expect(faccessat(op4, "test_fj1.txt", Int32(S_IRWXO), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op4, "test_fj1.txt", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op4, "test_fj1.txt", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
        @Expect(faccessat(op4, "", Int32(S_IXOTH), Int32(S_IRWXO)), Int32(-1))
    }
}
