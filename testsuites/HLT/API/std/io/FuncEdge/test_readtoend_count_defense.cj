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


var failures = 0

func check(name: String, ok: Bool, detail: String): Unit {
    if (ok) {
        println("PASS ${name} ${detail}")
    } else {
        println("FAIL ${name} ${detail}")
        failures += 1
    }
}

func bytesEq(a: Array<Byte>, b: Array<Byte>): Bool {
    if (a.size != b.size) {
        return false
    }
    for (i in 0..a.size) {
        if (a[i] != b[i]) {
            return false
        }
    }
    true
}

func showBytes(b: Array<Byte>): String {
    var sb = "["
    for (i in 0..b.size) {
        sb += "${b[i]}"
        if (i + 1 < b.size) {
            sb += ","
        }
    }
    sb += "]"
    sb
}

class Neg1Src <: InputStream & Seekable {
    let data: Array<Byte>
    let injectAt: Int64
    var pos: Int64 = 0
    var injected: Bool = false
    init(d: Array<Byte>, injectAt: Int64) {
        data = d
        this.injectAt = injectAt
    }
    public func read(buffer: Array<Byte>): Int64 {
        if (pos >= data.size) { return 0 }
        if (!injected && pos == injectAt) {
            injected = true
            return -1
        }
        var n = data.size - pos
        if (n > 1) { n = 1 }
        if (n > buffer.size) { n = buffer.size }
        for (i in 0..n) { buffer[i] = data[pos + i] }
        pos += n
        return n
    }
    public func seek(sp: SeekPosition): Int64 {
        match (sp) {
            case Begin(d) => pos = d; d
            case Current(d) => pos += d; pos
            case End(d) => pos = data.size + d; pos
        }
    }
    public prop position: Int64 { get() { pos } }
    public prop remainLength: Int64 {
        get() {
            let r = data.size - pos
            if (r < 0) { 0 } else { r }
        }
    }
}

class OverSrc <: InputStream & Seekable {
    let data: Array<Byte>
    let delta: Int64
    var pos: Int64 = 0
    init(d: Array<Byte>, delta: Int64) {
        data = d
        this.delta = delta
    }
    public func read(buffer: Array<Byte>): Int64 {
        var n = data.size - pos
        if (n > 4) { n = 4 }
        if (n > buffer.size) { n = buffer.size }
        if (n < 0) { n = 0 }
        for (i in 0..n) { buffer[i] = data[pos + i] }
        pos += n
        if (n == 0) { return 0 }
        return n + delta
    }
    public func seek(sp: SeekPosition): Int64 {
        match (sp) {
            case Begin(d) => pos = d; d
            case Current(d) => pos += d; pos
            case End(d) => pos = data.size + d; pos
        }
    }
    public prop position: Int64 { get() { pos } }
    public prop remainLength: Int64 {
        get() {
            let r = data.size - pos
            if (r < 0) { 0 } else { r }
        }
    }
}

class UnderSrc <: InputStream & Seekable {
    let data: Array<Byte>
    var pos: Int64 = 0
    init(d: Array<Byte>) { data = d }
    public func read(buffer: Array<Byte>): Int64 {
        var n = data.size - pos
        if (n > 4) { n = 4 }
        if (n > buffer.size) { n = buffer.size }
        if (n < 0) { n = 0 }
        for (i in 0..n) { buffer[i] = data[pos + i] }
        pos += n
        if (n == 0) { return 0 }
        return n - 2
    }
    public func seek(sp: SeekPosition): Int64 {
        match (sp) {
            case Begin(d) => pos = d; d
            case Current(d) => pos += d; pos
            case End(d) => pos = data.size + d; pos
        }
    }
    public prop position: Int64 { get() { pos } }
    public prop remainLength: Int64 {
        get() {
            let r = data.size - pos
            if (r < 0) { 0 } else { r }
        }
    }
}

main(): Int64 {
    var d1 = "THROW"
    var got1 = ArrayList<Byte>()
    try {
        let g = readToEnd(Neg1Src("ABCDEF".toArray(), 1))
        d1 = "OK"
        for (b in g) { got1.add(b) }
    } catch (e: Exception) {
        d1 = "THROW|${e.message}"
    }
    check("redReadToEndNegativeCountShouldNotLoseBytes", d1 == "OK" && bytesEq(got1.toArray(), "ABCDEF".toArray()),
        "${d1} got=${showBytes(got1.toArray())}")

    var d2 = "THROW"
    var got2 = ArrayList<Byte>()
    try {
        let g2 = readToEnd(OverSrc("ABCDEFGH".toArray(), 1000000))
        d2 = "OK"
        for (b in g2) { got2.add(b) }
    } catch (e: Exception) {
        d2 = "THROW|${e.message}"
    }
    check("redReadToEndOverclaimShouldNotCrash", d2 == "OK" && bytesEq(got2.toArray(), "ABCDEFGH".toArray()),
        "${d2} got=${showBytes(got2.toArray())}")

    var d3 = "THROW"
    var got3 = ArrayList<Byte>()
    try {
        let g3 = readToEnd(UnderSrc("ABCDEFGHIJKL".toArray()))
        d3 = "OK"
        for (b in g3) { got3.add(b) }
    } catch (e: Exception) {
        d3 = "THROW|${e.message}"
    }
    check("greenReadToEndUnderclaimShouldDeliverCountBytes", d3 == "OK" && bytesEq(got3.toArray(), "ABEFIJ".toArray()),
        "${d3} got=${showBytes(got3.toArray())}")

    return failures
}
