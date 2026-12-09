/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.net.*
import std.sync.*
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*

@When[os == "Windows"]
@Test
public class Test_TcpLingerRangePorted {

    @TestCase
    func case_linger_max_identity(): Unit {
        let client = TcpSocket("127.0.0.1", 1)
        client.linger = Some(Duration.second * 65535)
        @Expect(client.linger == Some(Duration.second * 65535))
        client.close()
    }

    @TestCase
    func case_linger_above_ushort_clamped(): Unit {
        let client = TcpSocket("127.0.0.1", 1)
        client.linger = Some(Duration.second * 65536)
        @Expect(client.linger == Some(Duration.second * 65535))
        client.linger = Some(Duration.second * 70000)
        @Expect(client.linger == Some(Duration.second * 65535))
        client.close()
    }

    @TestCase
    func case_linger_negative_rejected_control(): Unit {
        let client = TcpSocket("127.0.0.1", 1)
        var threw = false
        try {
            client.linger = Some(Duration.second * -1)
        } catch (e: IllegalArgumentException) {
            threw = true
        }
        @Expect(threw)
        client.close()
    }

    @TestCase
    func case_linger_midrange_and_none(): Unit {
        let client = TcpSocket("127.0.0.1", 1)
        client.linger = Some(Duration.minute * 90)
        @Expect(client.linger == Some(Duration.minute * 90))
        client.linger = None
        @Expect(client.linger == None)
        client.close()
    }
}
