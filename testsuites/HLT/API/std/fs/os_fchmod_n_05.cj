/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: test_fj_0.txt
// (!target_win) EXEC: %compiler %cmp_opt -o %output %f %cmp_utest_opt
// (!target_win) RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.posix.*
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class Test_os_fchmod_n_05 {
    @TestCase
    func case01(): Unit {

        var op0 = `open`("$CANGJIE_HOME/../source/testcases/HLT/test_fj_0.txt", O_RDONLY)
            // Scenario: 入参是绝对路径
        @Expect(fchmod(op0, UInt32(S_IRUSR)), Int32(-1))
        @Expect(fchmod(op0, UInt32(S_IWUSR)), Int32(-1))
        @Expect(fchmod(op0, UInt32(S_IXUSR)), Int32(-1))
        @Expect(fchmod(op0, UInt32(S_IRWXU)), Int32(-1))
        @Expect(fchmod(op0, UInt32(S_IRGRP)), Int32(-1))
        @Expect(fchmod(op0, UInt32(S_IWGRP)), Int32(-1))
        @Expect(fchmod(op0, UInt32(S_IXGRP)), Int32(-1))
        @Expect(fchmod(op0, UInt32(S_IRWXG)), Int32(-1))
        @Expect(fchmod(op0, UInt32(S_IROTH)), Int32(-1))
        @Expect(fchmod(op0, UInt32(S_IWOTH)), Int32(-1))
        @Expect(fchmod(op0, UInt32(S_IXOTH)), Int32(-1))
        @Expect(fchmod(op0, UInt32(S_IRWXO)), Int32(-1))
    }
}
