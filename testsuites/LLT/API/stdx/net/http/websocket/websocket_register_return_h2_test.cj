/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// DEPENDENCE: ../../tls/files
// DEPENDENCE: ../../../../asan
// DEPENDENCE: ../config
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %compile_lib_opt asan/asanGC.cj -o asan.%middle
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %compile_lib_opt config/tlsconfig.cj -o tlsconfig.%middle
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %f asan.%middle tlsconfig.%middle -o %output %cmp_utest_opt
// RUN-EXEC-PIPE-0: %set_stdx_path %run %run_opt %output %run_utest_opt %run_args 2>&1 | compare %f

/*
 * Test description:
 *      Test that a WebSocket upgraded over HTTP/2 (extended CONNECT, RFC 8441) survives
 *      the return of the server handler. The handler only upgrades the connection and
 *      registers the session, then returns immediately; the whole session is then driven
 *      from outside the handler, mirroring the HTTP/1.1 upgrade semantics.
 * Test API:
 *      public static func upgradeFromClient(client: Client, url: URL, version!: Protocol, ...): (WebSocket, HttpHeaders)
 *      public static func upgradeFromServer(ctx: HttpContext, ...): WebSocket
 *      public func write(frameType: WebSocketFrameType, byteArray: Array<UInt8>): Unit
 *      public func read(): WebSocketFrame
 */
package tests.websocket

import stdx.net.http.*
import stdx.crypto.kit
import stdx.encoding.url.*
import std.net.*
import std.unittest.*
import std.unittest.testmacro.*
import std.time.*
import std.sync.*
import std.collection.*
import stdx.log.*
import stdx.net.tls.*
import stdx.crypto.x509.X509Certificate
import {asan.*, tlsconfig.*}

var registerReturnWs: Option<WebSocket> = None<WebSocket>

var finiteTimeoutWs: Option<WebSocket> = None<WebSocket>

var plainConnectWs: Option<WebSocket> = None<WebSocket>

func readFullMessageH2(ws: WebSocket): (WebSocketFrameType, Array<UInt8>) {
    let data = ArrayList<UInt8>()
    var frameType: WebSocketFrameType = TextWebFrame
    while (true) {
        let frame = ws.read()
        if (frame.frameType != ContinuationWebFrame) {
            frameType = frame.frameType
        }
        for (byte in frame.payload) {
            data.add(byte)
        }
        if (frame.fin) {
            break
        }
    }
    return (frameType, data.toArray())
}

@Test
class TestWebSocketRegisterAndReturnH2 {
    let server = ServerBuilder()
        .addr("127.0.0.1")
        .port(0)
        .tlsConfig(serverConfig())
        .enableConnectProtocol(true)
        .build()

    // server with finite readTimeout/writeTimeout: the upgraded session must not be
    // killed by the per-request timers, which are cancelled when the handler returns
    let finiteTimeoutServer = ServerBuilder()
        .addr("127.0.0.1")
        .port(0)
        .tlsConfig(serverConfig())
        .enableConnectProtocol(true)
        .readTimeout(1 * Duration.second)
        .writeTimeout(1 * Duration.second)
        .build()

    // dedicated server for the pooled-stream reuse regression
    let plainConnectServer = ServerBuilder()
        .addr("127.0.0.1")
        .port(0)
        .tlsConfig(serverConfig())
        .enableConnectProtocol(true)
        .build()

    @TestCase
    func webSocketSessionSurvivesHandlerReturn(): Unit {
        // The handler only upgrades and registers the session, then returns immediately.
        // Per RFC 8441 sec.5, the stream is used "as if it were the TCP connection" and
        // must stay OPEN after the handler returns, as the HTTP/1.1 server already does.
        server.distributor.register("/webSocket", { ctx =>
            registerReturnWs = Some(WebSocket.upgradeFromServer(ctx))
        })
        spawn { server.serve() }
        while (server.port == 0) {
            sleep(Duration.millisecond)
        }

        let client = ClientBuilder().tlsConfig(clientConfig()).readTimeout(10 * Duration.second).build()
        try {
            let (ws, _) = WebSocket.upgradeFromClient(client,
                URL.parse("wss://127.0.0.1:${server.port}/webSocket"), version: HTTP2_0)

            // Wait until the handler has registered the upgraded session.
            var waited = 0
            while (registerReturnWs.isNone() && waited < 5000) {
                sleep(Duration.millisecond)
                waited += 1
            }
            let serverWs = registerReturnWs.getOrThrow()

            // The session is driven entirely after the handler returned.
            ws.write(TextWebFrame, "h2-ws".toArray(), frameSize: 4096)
            let (op, payload) = readFullMessageH2(serverWs)
            @Expect(op, TextWebFrame)
            @Expect(String.fromUtf8(payload), "h2-ws")

            serverWs.write(TextWebFrame, "echo-h2-ws".toArray(), frameSize: 4096)
            let (op2, payload2) = readFullMessageH2(ws)
            @Expect(op2, TextWebFrame)
            @Expect(String.fromUtf8(payload2), "echo-h2-ws")

            // Orderly close of both sides after the handler returned.
            ws.closeConn()
            serverWs.closeConn()
        } catch (e: Exception) {
            @Fail("WS over H2 session should survive handler return: ${e.message}")
        }
        registerReturnWs = None<WebSocket>
        client.close()
        server.close()
        asanGC()
        println("websocket_register_return_h2_test_ok")
    }

    @TestCase
    func webSocketSessionSurvivesFiniteTimeouts(): Unit {
        // The handler only upgrades and registers the session, then returns immediately.
        // With finite readTimeout/writeTimeout configured on the server, the per-request
        // timers must be cancelled when the handler returns, otherwise the live session
        // would be killed by a spurious ProtocolError reset (secbot review of PR 1015).
        finiteTimeoutServer.distributor.register("/webSocket", { ctx =>
            finiteTimeoutWs = Some(WebSocket.upgradeFromServer(ctx))
        })
        spawn { finiteTimeoutServer.serve() }
        while (finiteTimeoutServer.port == 0) {
            sleep(Duration.millisecond)
        }

        let client = ClientBuilder().tlsConfig(clientConfig()).readTimeout(10 * Duration.second).build()
        try {
            let (ws, _) = WebSocket.upgradeFromClient(client,
                URL.parse("wss://127.0.0.1:${finiteTimeoutServer.port}/webSocket"), version: HTTP2_0)

            var waited = 0
            while (finiteTimeoutWs.isNone() && waited < 5000) {
                sleep(Duration.millisecond)
                waited += 1
            }
            let serverWs = finiteTimeoutWs.getOrThrow()

            // Stay idle for 3 seconds, three times longer than both timeouts: the
            // session must survive the read and write timers triggered on the server.
            sleep(3 * Duration.second)

            ws.write(TextWebFrame, "h2-ws".toArray(), frameSize: 4096)
            let (op, payload) = readFullMessageH2(serverWs)
            @Expect(op, TextWebFrame)
            @Expect(String.fromUtf8(payload), "h2-ws")

            serverWs.write(TextWebFrame, "echo-h2-ws".toArray(), frameSize: 4096)
            let (op2, payload2) = readFullMessageH2(ws)
            @Expect(op2, TextWebFrame)
            @Expect(String.fromUtf8(payload2), "echo-h2-ws")

            ws.closeConn()
            serverWs.closeConn()
        } catch (e: Exception) {
            @Fail("WS over H2 session should survive finite read/write timeouts: ${e.message}")
        }
        finiteTimeoutWs = None<WebSocket>
        client.close()
        finiteTimeoutServer.close()
        asanGC()
    }

    @TestCase
    func plainConnectResponseAfterUpgradedSessionClose(): Unit {
        // Regression for a pooled-stream reuse defect (compatibility check of PR 1015):
        // a successful upgrade once left HttpEngineConn2.connectUpgraded set and
        // reset() did not clear it, so a plain (non-extended) CONNECT reusing the
        // pooled stream was misjudged as upgraded and its response never reached
        // the client. The upgraded session is closed first to return the stream to
        // the pool, then a plain CONNECT on the same connection must be answered.
        plainConnectServer.distributor.register("/webSocketReuse", { ctx =>
            plainConnectWs = Some(WebSocket.upgradeFromServer(ctx))
        })
        plainConnectServer.distributor.register("/plain", { ctx =>
            ctx.responseBuilder.status(404)
        })
        spawn { plainConnectServer.serve() }
        while (plainConnectServer.port == 0) {
            sleep(Duration.millisecond)
        }

        let client = ClientBuilder().tlsConfig(clientConfig()).readTimeout(10 * Duration.second).build()
        try {
            // stream 1: successful extended CONNECT upgrade; closing the session
            // purges the stream and returns it to the server-side stream pool
            let (ws, _) = WebSocket.upgradeFromClient(client,
                URL.parse("wss://127.0.0.1:${plainConnectServer.port}/webSocketReuse"), version: HTTP2_0)
            ws.closeConn()

            // wait for the server to purge the closed stream and pool it
            sleep(500 * Duration.millisecond)

            // stream 2: a plain CONNECT on the same connection reuses the pooled
            // stream; its rejection response must be flushed to the client
            let (resp, socketOpt) = client.connect(
                "https://127.0.0.1:${plainConnectServer.port}/plain", version: HTTP2_0)
            @Expect(resp.status, 404)
            @Assert(socketOpt.isNone())
        } catch (e: Exception) {
            @Fail("plain CONNECT after an upgraded session should still get its response: ${e.message}")
        }
        plainConnectWs = None<WebSocket>
        client.close()
        plainConnectServer.close()
        asanGC()
    }
}
/* SCAN-IN
websocket_register_return_h2_test_ok
 */
