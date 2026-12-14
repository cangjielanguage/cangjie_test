/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// EXEC: %run %run_opt %n.%suffix %run_utest_opt %run_args

import std.net.*
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestTcpLingerZero {
    // issue 1156: Some(Duration.Zero) used to be silently clamped to Some(1s).
    // SO_LINGER on + 0 is a functional value (abortive close / immediate RST on
    // both POSIX and Windows), so it must round-trip as Some(0); negative values
    // keep throwing IllegalArgumentException per the documented contract.

    @TestCase
    func lingerZeroRoundTrips(): Unit {
        try (socket = TcpSocket("127.0.0.1", 0)) {
            socket.linger = Some(Duration.Zero)
            let readBack = socket.linger
            @Assert(readBack.isSome())
            @Assert(readBack.getOrThrow() == Duration.Zero)
        }
    }

    @TestCase
    func lingerNonZeroRoundTrips(): Unit {
        try (socket = TcpSocket("127.0.0.1", 0)) {
            socket.linger = Some(Duration.second * 2)
            let readBack = socket.linger
            @Assert(readBack.isSome())
            @Assert(readBack.getOrThrow() == Duration.second * 2)
        }
    }

    @TestCase
    func lingerSubSecondBumpsToOneSecond(): Unit {
        // positive sub-second values must keep graceful-close semantics (bumped
        // to 1s) instead of being truncated to zero (which would mean RST)
        try (socket = TcpSocket("127.0.0.1", 0)) {
            socket.linger = Some(Duration.millisecond * 500)
            let readBack = socket.linger
            @Assert(readBack.isSome())
            @Assert(readBack.getOrThrow() == Duration.second)
        }
    }

    @TestCase
    func lingerNegativeStillThrows(): Unit {
        try (socket = TcpSocket("127.0.0.1", 0)) {
            var caught = false
            try {
                socket.linger = Some(Duration.second * -1)
            } catch (e: IllegalArgumentException) {
                caught = true
            }
            @Assert(caught)
        }
    }

    @TestCase
    func lingerNoneDisables(): Unit {
        try (socket = TcpSocket("127.0.0.1", 0)) {
            socket.linger = Some(Duration.second * 2)
            socket.linger = None
            @Assert(socket.linger.isNone())
        }
    }
}
