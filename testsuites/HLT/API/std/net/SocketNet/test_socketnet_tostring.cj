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

import std.net.*
import std.unittest.*

@Test
public class Test_SocketNet_ToString {
    @TestCase
    func test_toString() {
        @Expect(SocketNet.TCP.toString(), "tcp")
        @Expect(SocketNet.UDP.toString(), "udp")
        @Expect(SocketNet.UNIX.toString(), "unix")
    }

    @TestCase
    func test_equatable() {
        @Expect(SocketNet.UNIX == SocketNet.UNIX)
        @Expect(SocketNet.UNIX != SocketNet.TCP)
    }
}
