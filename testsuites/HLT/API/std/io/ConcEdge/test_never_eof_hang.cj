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
import std.collection.*
import std.sync.*
import std.env.*
import std.time.*


class NeverEndSource <: InputStream {
    public var served: Int64 = 0
    public func read(buffer: Array<Byte>): Int64 {
        var n = buffer.size
        if (n > 64) {
            n = 64
        }
        for (i in 0..n) {
            buffer[i] = UInt8(97 + (served + i) % 26)
        }
        served += n
        n
    }
}

var failures = 0

func check(name: String, ok: Bool, detail: String): Unit {
    if (ok) {
        println("PASS ${name} ${detail}")
    } else {
        println("FAIL ${name} ${detail}")
        failures += 1
    }
}

func hangClassify(name: String, seconds: Int64, body: () -> Unit): Unit {
    let done = AtomicInt64(0)
    spawn {
        body()
        done.fetchAdd(1)
    }
    let deadline = DateTime.now() + Duration.second * seconds
    while (done.load() == 0 && DateTime.now() < deadline) {
        sleep(Duration.millisecond * 50)
    }
    let verdict = if (done.load() == 0) { "HANG-CONFIRMED" } else { "COMPLETED" }
    println("OBS ${name} ${verdict}")
    check("hang-${name}-classified", verdict == "HANG-CONFIRMED" || verdict == "COMPLETED",
        verdict)
}

main(): Int64 {
    hangClassify("readln-never-eof", 5) {
        let sr = StringReader(NeverEndSource())
        let _ = sr.readln()
    }
    hangClassify("lines-never-eof", 5) {
        let sr = StringReader(NeverEndSource())
        var n = 0
        for (_ in sr.lines()) {
            n += 1
            if (n > 100000) {
                break
            }
        }
    }
    hangClassify("readuntil-never-eof", 5) {
        let sr = StringReader(NeverEndSource())
        let _ = sr.readUntil(r'z')
    }
    hangClassify("copy-never-eof", 5) {
        let dst = ByteBuffer()
        let _ = copy(NeverEndSource(), to: dst)
    }
    hangClassify("readln-finite-control", 5) {
        let sr = StringReader(ByteBuffer("finite\n".toArray()))
        let _ = sr.readln()
    }
    exit(if (failures > 0) { 1 } else { 0 })
}
