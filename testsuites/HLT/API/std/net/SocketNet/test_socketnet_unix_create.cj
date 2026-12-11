/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// (CJNATIVE and Linux) EXEC: %compiler %cmp_opt %f -o %output --test
// (CJNATIVE and Linux) RUN-EXEC: %run %run_opt %output %run_args

import std.fs.*
import std.net.*
import std.random.*
import std.unittest.*

@Test
class Test_SocketNet_Unix_Create {
    @TestCase
    func test_unix_server_socket_bind() {
        let path = "/tmp/cj_socketnet_test_${Random().nextUInt64()}.sock"
        try (server = UnixServerSocket(bindAt: path)) {
            server.bind()
            @Expect(exists(path))
            @Expect(server.localAddress.toString(), path)
        }
        remove(path)
    }
}
