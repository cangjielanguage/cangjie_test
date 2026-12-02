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

foreign {
    func free(ptr: CPointer<Unit>): Unit
    func malloc(size: UIntNative): CPointer<Unit>
}

@Test
public class Test_TcpSocketOptions {

    @TestCase
    func case_no_delay(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        client.noDelay = false
        @Expect(!client.noDelay)
        client.noDelay = true
        @Expect(client.noDelay)
        client.close()
    }

    @TestCase
    func case_linger(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        client.linger = Some(Duration.second * 3)
        @Expect(client.linger == Some(Duration.second * 3))
        client.linger = None
        @Expect(client.linger == None)
        client.close()
    }

    @TestCase
    func case_timeouts(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        @Expect(client.readTimeout == None)
        @Expect(client.writeTimeout == None)
        client.readTimeout = Some(Duration.second * 7)
        client.writeTimeout = Some(Duration.second * 11)
        @Expect(client.readTimeout == Some(Duration.second * 7))
        @Expect(client.writeTimeout == Some(Duration.second * 11))
        client.close()
    }

    @TestCase
    func case_buffer_sizes(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        @Expect(client.receiveBufferSize > 0)
        @Expect(client.sendBufferSize > 0)
        client.receiveBufferSize = 65536
        client.sendBufferSize = 32768
        @Expect(client.receiveBufferSize > 0)
        @Expect(client.sendBufferSize > 0)
        client.close()
    }

    @TestCase
    func case_keep_alive(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64((server.localAddress as IPSocketAddress).getOrThrow().port))
                ready.dec()
                let conn = server.accept()
                sleep(Duration.millisecond * 500)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let client = TcpSocket("127.0.0.1", port)
        client.connect()
        @Expect(client.keepAlive == None)
        client.keepAlive = Some(SocketKeepAliveConfig())
        let back = client.keepAlive
        @Expect(back.isSome())
        @Expect(back.getOrThrow().idle == Duration.second * 45)
        @Expect(back.getOrThrow().interval == Duration.second * 5)
        @Expect(back.getOrThrow().count == 5)
        client.keepAlive = Some(SocketKeepAliveConfig(idle: Duration.second * 9, interval: Duration.second * 4, count: 7))
        let back2 = client.keepAlive
        @Expect(back2.isSome())
        @Expect(back2.getOrThrow().idle == Duration.second * 9)
        @Expect(back2.getOrThrow().interval == Duration.second * 4)
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_keep_alive_unconnected(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        client.keepAlive = Some(SocketKeepAliveConfig(idle: Duration.second * 9, interval: Duration.second * 4, count: 7))
        let back = client.keepAlive
        var roundtrip = false
        if (back.isSome()) {
            roundtrip = back.getOrThrow().idle == Duration.second * 9
                && back.getOrThrow().interval == Duration.second * 4
        }
        @Expect(roundtrip)
        client.close()
    }

    @TestCase
    func case_server_props(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.backlogSize = 128
        @Expect(server.backlogSize == 128)
        server.reuseAddress = true
        @Expect(server.reuseAddress)
        @Expect(server.bindToDevice == None)
        @Expect(server.toString().size > 0)
        server.close()
    }

    @TestCase
    func case_bool_options(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        client.setSocketOptionBool(OptionLevel.SOCKET, SocketOptions.SO_KEEPALIVE, true)
        @Expect(client.getSocketOptionBool(OptionLevel.SOCKET, SocketOptions.SO_KEEPALIVE))
        client.setSocketOptionBool(OptionLevel.SOCKET, SocketOptions.SO_KEEPALIVE, false)
        @Expect(!client.getSocketOptionBool(OptionLevel.SOCKET, SocketOptions.SO_KEEPALIVE))
        client.close()
    }

    @TestCase
    func case_intnative_options(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        client.setSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_NODELAY, 0)
        @Expect(client.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_NODELAY) == 0)
        client.setSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_NODELAY, 1)
        @Expect(client.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_NODELAY) == 1)
        client.close()
    }

    @TestCase
    func case_pointer_options(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        var before: Int32 = -1
        var afterSet: Int32 = -1
        unsafe {
            let valueBuffer = malloc(sizeOf<Int32>())
            let int32Ptr = CPointer<Int32>(valueBuffer)
            let lenArray = Array<UIntNative>(1, repeat: sizeOf<Int32>())
            let lenPtr = acquireArrayRawData(lenArray)
            try {
                server.getSocketOption(OptionLevel.SOCKET, SocketOptions.SO_RCVBUF, CPointer(int32Ptr), lenPtr.pointer)
                before = int32Ptr.read()
            } finally {
                free(valueBuffer)
                releaseArrayRawData(lenPtr)
            }
        }
        server.setSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_RCVBUF, 65536)
        unsafe {
            let valueBuffer = malloc(sizeOf<Int32>())
            let int32Ptr = CPointer<Int32>(valueBuffer)
            let lenArray = Array<UIntNative>(1, repeat: sizeOf<Int32>())
            let lenPtr = acquireArrayRawData(lenArray)
            try {
                server.getSocketOption(OptionLevel.SOCKET, SocketOptions.SO_RCVBUF, CPointer(int32Ptr), lenPtr.pointer)
                afterSet = int32Ptr.read()
            } finally {
                free(valueBuffer)
                releaseArrayRawData(lenPtr)
            }
        }
        @Expect(before > 0)
        @Expect(afterSet > 0)
        server.close()
    }

    @TestCase
    func case_acceptconn_listening(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        @Expect(server.getSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_ACCEPTCONN) != 0)
        server.close()
    }
}
