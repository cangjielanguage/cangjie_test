import std.io.*
import std.crypto.digest.*
import std.collection.*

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
// NOTE (attribution): this file tests std.crypto.digest (NOT std.io) -- it
// lives under io/FuncEdge because the 8447 HLT tree has no std\crypto branch
// yet (crypto package has no HLT presence today). If/when an official
// std\crypto HLT tree is created, this file should migrate to
// HLT\API\std\crypto\DigestEdge\.
// ISSUE 42 RED PINS: digest<T>(algorithm, input: InputStream) trusts the
// source returned count (cryptolib.cj: read -> `algorithm.write(buffer[..len])`
// with no clamp; negative len -> `buffer[..-1]` Range out of bounds THROW).
// Evidence (RecordingDigest oracle): overclaiming source feeds 30000B to the
// algorithm for 20000B real bytes -- 10000 STALE NUL bytes enter the digest
// (silent hash corruption); underclaiming source silently skips
// written-but-unclaimed bytes (fed=10000/20000); negative count crashes.
// Defensive oracle: clamp => fed == corpus exactly, staleTail == 0, no throw.
// Green control: honest source feeds exactly the corpus.
import std.io.*
import std.crypto.digest.*
import std.collection.*


var failures = 0

func check(name: String, ok: Bool, detail: String): Unit {
    if (ok) {
        println("PASS ${name} ${detail}")
    } else {
        println("FAIL ${name} ${detail}")
        failures += 1
    }
}

func mkCorpus(n: Int64): Array<Byte> {
    var acc = ArrayList<Byte>()
    for (i in 0..n) {
        acc.add(UInt8(65 + (i * 7 + i / 251) % 26))
    }
    acc.toArray()
}

// recorder: fed/calls + stale-tail count (digest chunk buffer zero-init =>
// unclaimed tail bytes read back as 0x00; corpus bytes are 65..90)
class RecordingDigest <: Digest {
    var fed: Int64 = 0
    var staleTail: Int64 = 0
    var summary: String = ""
    public prop size: Int64 {
        get() { 32 }
    }
    public prop blockSize: Int64 {
        get() { 64 }
    }
    public prop algorithm: String {
        get() { "RecordingDigest" }
    }
    public func write(buffer: Array<Byte>): Unit {
        fed += buffer.size
        var tail = 0
        let n = buffer.size
        while (tail < n && buffer[n - 1 - tail] == 0) {
            tail += 1
        }
        staleTail += tail
    }
    public func finish(): Array<Byte> {
        summary = "fed=${fed} staleTail=${staleTail}"
        Array<Byte>(32, repeat: 0xAB)
    }
    public func finish(to!: Array<Byte>): Unit {
    }
    public func reset(): Unit {
        fed = 0
        staleTail = 0
    }
}

// serves 4 corpus bytes per call, claims n + delta; honest 0 at real EOF
class OverSrcDg <: InputStream {
    let data: Array<Byte>
    let delta: Int64
    var pos: Int64 = 0
    init(d: Array<Byte>, delta: Int64) {
        data = d
        this.delta = delta
    }
    public func read(buffer: Array<Byte>): Int64 {
        var n = data.size - pos
        if (n > 4) {
            n = 4
        }
        if (n > buffer.size) {
            n = buffer.size
        }
        if (n < 0) {
            n = 0
        }
        for (i in 0..n) {
            buffer[i] = data[pos + i]
        }
        pos += n
        if (n == 0) {
            return 0
        }
        return n + delta
    }
}

// serves 4 bytes per call, claims n - 2 (underclaim)
class UnderSrcDg <: InputStream {
    let data: Array<Byte>
    var pos: Int64 = 0
    init(d: Array<Byte>) {
        data = d
    }
    public func read(buffer: Array<Byte>): Int64 {
        var n = data.size - pos
        if (n > 4) {
            n = 4
        }
        if (n > buffer.size) {
            n = buffer.size
        }
        if (n < 0) {
            n = 0
        }
        for (i in 0..n) {
            buffer[i] = data[pos + i]
        }
        pos += n
        if (n == 0) {
            return 0
        }
        return n - 2
    }
}

// serves 4 bytes per call; one -1 mid-stream (no write, no progress)
class NegSrcDg <: InputStream {
    let data: Array<Byte>
    var pos: Int64 = 0
    var injected: Bool = false
    init(d: Array<Byte>) {
        data = d
    }
    public func read(buffer: Array<Byte>): Int64 {
        if (pos >= data.size) {
            return 0
        }
        if (!injected && pos >= data.size / 2) {
            injected = true
            return -1
        }
        var n = data.size - pos
        if (n > 4) {
            n = 4
        }
        if (n > buffer.size) {
            n = buffer.size
        }
        for (i in 0..n) {
            buffer[i] = data[pos + i]
        }
        pos += n
        return n
    }
}

main(): Int64 {
    let RAW = mkCorpus(20000)

    // green control: honest stream feeds exactly the corpus
    let alg0 = RecordingDigest()
    var d0 = "THROW"
    try {
        let _ = digest(alg0, ByteBuffer(RAW))
        d0 = "OK"
    } catch (e: Exception) {
        d0 = "THROW|${e.message}"
    }
    check("greenDigestHonestExact", d0 == "OK" && alg0.summary == "fed=20000 staleTail=0",
        "${d0} ${alg0.summary}")

    // red pin 1: overclaiming source -> stale bytes enter the digest
    let alg1 = RecordingDigest()
    var d1 = "THROW"
    try {
        let _ = digest(alg1, OverSrcDg(RAW, 2))
        d1 = "OK"
    } catch (e: Exception) {
        d1 = "THROW|${e.message}"
    }
    check("redDigestOverclaimNoStale", d1 == "OK" && alg1.summary == "fed=20000 staleTail=0",
        "${d1} ${alg1.summary} (corruption shape = fed=30000 staleTail=10000)")

    // red pin 2: underclaiming source -> no silent skip of written bytes
    let alg2 = RecordingDigest()
    var d2 = "THROW"
    try {
        let _ = digest(alg2, UnderSrcDg(RAW))
        d2 = "OK"
    } catch (e: Exception) {
        d2 = "THROW|${e.message}"
    }
    check("redDigestUnderclaimFullFeed", d2 == "OK" && alg2.summary == "fed=20000 staleTail=0",
        "${d2} ${alg2.summary} (count-trust shape = fed=10000)")

    // red pin 3: negative count must not crash with an internal slice OOB
    let alg3 = RecordingDigest()
    var d3 = "NO-THROW"
    try {
        let _ = digest(alg3, NegSrcDg(RAW))
    } catch (e: Exception) {
        d3 = "THROW|${e.message}"
    }
    check("redDigestNegativeCountNoCrash", d3 == "NO-THROW" && alg3.summary.contains("fed="),
        "${d3} ${alg3.summary} (crash shape = Range out of bounds '[0, -1)' vs size '64')")

    return failures
}
