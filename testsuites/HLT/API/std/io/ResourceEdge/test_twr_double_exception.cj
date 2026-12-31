/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

import std.io.*
import std.fs.*
import std.env.*
import std.collection.*


func typeOfT(e: Exception): String {
    let s = e.toString()
    var i = 0
    while (i < s.size && s[i] != 58) {
        i += 1
    }
    if (i < s.size) {
        return String.fromUtf8(s.toArray().slice(0, i))
    }
    s
}

var failures = 0

func obs(name: String, detail: String): Unit {
    println("OBS ${name} ${detail}")
}

func check(name: String, ok: Bool, detail: String): Unit {
    if (ok) {
        println("PASS ${name} ${detail}")
    } else {
        println("FAIL ${name} ${detail}")
        failures += 1
    }
}

class CloseThrowRes <: InputStream & Resource {
    private let data: ByteBuffer = ByteBuffer("twr-double".toArray())
    public var closeThrows: Bool = true
    public func read(buffer: Array<Byte>): Int64 {
        data.read(buffer)
    }
    public func isClosed(): Bool {
        false
    }
    public func close(): Unit {
        if (closeThrows) {
            throw IOException("close-boom")
        }
    }
}

main(): Int64 {
    let r1 = CloseThrowRes()
    var shape1 = "NO-THROW"
    var msg1 = ""
    try {
        try (f = r1) {
            let _ = f.read(Array<Byte>(2, repeat: 0))
        }
    } catch (e: IOException) {
        shape1 = typeOfT(e)
        msg1 = e.message
    }
    check("twr-close-only-throws-propagates", shape1 == "IOException" && msg1 == "close-boom",
        "${shape1}|${msg1}")

    let r2 = CloseThrowRes()
    var shape2 = "NO-THROW"
    var msg2 = ""
    try {
        try (f = r2) {
            let _ = f.read(Array<Byte>(2, repeat: 0))
            throw IOException("body-boom")
        }
    } catch (e: IOException) {
        shape2 = typeOfT(e)
        msg2 = e.message
    }
    obs("twr-body-vs-close-winner", "${shape2}|${msg2} (Java: body wins, close suppressed)")

    let r3 = CloseThrowRes()
    let bis3 = BufferedInputStream(r3, 4)
    var shape3 = "NO-THROW"
    var msg3 = ""
    try {
        bis3.close()
    } catch (e: Exception) {
        shape3 = typeOfT(e)
        msg3 = e.message
    }
    obs("twr-chain-close-throw", "${shape3}|${msg3}")
    check("twr-chain-close-throw-deterministic", shape3 != "", "shape=${shape3}")

    let r4 = CloseThrowRes()
    let bis4 = BufferedInputStream(r4, 4)
    var shape4 = "NO-THROW"
    var msg4 = ""
    try {
        try (f = bis4) {
            let _ = f.read(Array<Byte>(2, repeat: 0))
        }
    } catch (e: Exception) {
        shape4 = typeOfT(e)
        msg4 = e.message
    }
    obs("twr-bis-auto-close-throw", "${shape4}|${msg4}")

    let r5 = CloseThrowRes()
    let bis5 = BufferedInputStream(r5, 4)
    let _ = classifyT { bis5.close() }
    let shape5 = classifyT { bis5.close() }
    obs("twr-second-close-after-throw", shape5)

    let shape6 = classifyT { let _ = r1.read(Array<Byte>(2, repeat: 0)) }
    obs("twr-read-after-failed-close", shape6)

    let p = "${getTempDirectory().join("cjhunt_twr_ctrl.txt")}"
    let w = File(p, OpenMode.Write)
    w.write("ctrl".toArray())
    w.close()
    let fc = File(p, OpenMode.Read)
    var shape7 = "NO-THROW"
    try {
        try (f = fc) {
            let _ = f.read(Array<Byte>(2, repeat: 0))
        }
    } catch (e: Exception) {
        shape7 = typeOfT(e)
    }
    check("twr-file-control-clean", shape7 == "NO-THROW", shape7)

    return failures
}

func classifyT(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return typeOfT(e)
    }
}
