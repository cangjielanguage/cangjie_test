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
import std.fs.*
import std.process.*
import std.collection.*
import std.time.*

const I23_FLAG = "issue23_child_done.flag"
const I23_FLAG2 = "issue23_child_noclose_done.flag"

func i23ExeFromCmdLine(cl: String): String {
    var s = cl
    if (s.size >= 2 && s[0] == 0x5Bu8 && s[s.size - 1] == 0x5Du8) {
        s = s[1..s.size - 1]
    }
    var end = s.size
    var inQuote = false
    var i = 0
    while (i < s.size) {
        let b = s[i]
        if (b == 0x22u8) {
            inQuote = !inQuote
        } else {
            if (b == 0x2Cu8 && !inQuote) {
                end = i
                break
            }
        }
        i += 1
    }
    s = s[0..end]
    if (s.size >= 2 && s[0] == 0x22u8 && s[s.size - 1] == 0x22u8) {
        s = s[1..s.size - 1]
    }
    return s
}

func i23FlagDone(p: String): Bool {
    try {
        let b = File.readFrom(p)
        return b.size > 0
    } catch (e: Exception) {
        return false
    }
}

func i23DelQuiet(p: String): Unit {
    try {
        if (exists(p)) {
            removeIfExists(p)
        }
    } catch (e: Exception) {
    }
}

func i23SaPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

func i23SpawnChild(marker: String): (Bool, Int64) {
    let full = HashMap<String, String>()
    for ((k, v) in Process.current.environment) {
        full.add(k, v)
    }
    full.add("ISSUE23_CHILD_MODE", marker)
    let exePath = i23ExeFromCmdLine("${Process.current.commandLine}")
    var code = -1
    var spawnOk = true
    try {
        code = execute(exePath, [], environment: full, stdOut: ProcessRedirect.Discard, stdErr: ProcessRedirect.Discard, timeout: Some(Duration.second * 60))
    } catch (e: Exception) {
        spawnOk = false
        println("[issue23-pin] spawn failed: ${e}")
    }
    return (spawnOk, code)
}

@Test
public class Test_WriteAbortProcessPorted {

    @TestCase
    func case_write_abort_child_process_survives(): Unit {
        let childMode = Process.current.environment.get("ISSUE23_CHILD_MODE") ?? ""
        if (childMode == "1") {
            let big = Array<Byte>(1024, repeat: 0x99u8)
            for (_ in 0..2) {
                let sink = TcpServerSocket(bindAt: 0)
                sink.bind()
                let sport = i23SaPort(sink.localAddress)
                let c = TcpSocket("127.0.0.1", sport)
                c.connect(timeout: Some(Duration.second * 2))
                c.writeTimeout = Some(Duration.millisecond * 100)
                try {
                    for (_ in 0..4) {
                        for (_ in 0..1024) {
                            c.write(big)
                        }
                    }
                } catch (e: SocketTimeoutException) {
                }
                c.close()
                sink.close()
            }
            File.appendTo(I23_FLAG, "done".toArray())
            return
        }
        if (childMode != "") {
            return
        }
        i23DelQuiet(I23_FLAG)
        let (spawnOk, code) = i23SpawnChild("1")
        println("[issue23-pin] v1(close) childExit=${code} flagDone=${i23FlagDone(I23_FLAG)}")
        @Expect(spawnOk)
        @Expect(code == 0)
        @Expect(i23FlagDone(I23_FLAG))
        i23DelQuiet(I23_FLAG)
    }

    @TestCase
    func case_write_abort_noclose_child_survives(): Unit {
        let childMode = Process.current.environment.get("ISSUE23_CHILD_MODE") ?? ""
        if (childMode == "2") {
            let big = Array<Byte>(1024, repeat: 0x99u8)
            let openC = ArrayList<TcpSocket>()
            for (_ in 0..2) {
                let sink = TcpServerSocket(bindAt: 0)
                sink.bind()
                let sport = i23SaPort(sink.localAddress)
                let c = TcpSocket("127.0.0.1", sport)
                c.connect(timeout: Some(Duration.second * 2))
                c.writeTimeout = Some(Duration.millisecond * 100)
                try {
                    for (_ in 0..4) {
                        for (_ in 0..1024) {
                            c.write(big)
                        }
                    }
                } catch (e: SocketTimeoutException) {
                }
                openC.add(c)
            }
            for (s in openC) {
                s.close()
            }
            File.appendTo(I23_FLAG2, "done".toArray())
            return
        }
        if (childMode != "") {
            return
        }
        i23DelQuiet(I23_FLAG2)
        let (spawnOk, code) = i23SpawnChild("2")
        println("[issue23-pin] v2(noclose) childExit=${code} flagDone=${i23FlagDone(I23_FLAG2)}")
        @Expect(spawnOk)
        @Expect(code == 0)
        @Expect(i23FlagDone(I23_FLAG2))
        i23DelQuiet(I23_FLAG2)
    }
}
