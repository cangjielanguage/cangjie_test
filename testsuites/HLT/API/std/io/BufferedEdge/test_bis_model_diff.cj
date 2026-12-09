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


class CountingSrc8 <: InputStream & Seekable {
    let data: Array<Byte>
    public var pos: Int64 = 0
    public var calls: Int64 = 0
    public var callSizes: ArrayList<Int64>
    init(data: Array<Byte>) {
        this.data = data
        this.callSizes = ArrayList<Int64>()
    }
    public func seek(sp: SeekPosition): Int64 {
        match (sp) {
            case SeekPosition.Begin(p) => pos = p
            case SeekPosition.Current(d) => pos += d
            case SeekPosition.End(dd) => pos = data.size + dd
        }
        pos
    }
    public prop position: Int64 {
        get() {
            pos
        }
    }
    public prop remainLength: Int64 {
        get() {
            data.size - pos
        }
    }
    public prop length: Int64 {
        get() {
            data.size
        }
    }
    public func read(buffer: Array<Byte>): Int64 {
        calls += 1
        var n = data.size - pos
        if (n > buffer.size) {
            n = buffer.size
        }
        for (i in 0..n) {
            buffer[i] = data[pos + i]
        }
        pos += n
        callSizes.add(n)
        n
    }
}

class ModelBis {
    var d: Array<Byte>
    public var srcPos: Int64 = 0
    var buf: ArrayList<Byte>
    public var calls: Int64 = 0
    public var callSizes: ArrayList<Int64>
    let cap: Int64
    init(data: Array<Byte>, cap: Int64) {
        this.d = data
        this.cap = cap
        this.buf = ArrayList<Byte>()
        this.callSizes = ArrayList<Int64>()
    }
    func fill(): Int64 {
        let n = minM(cap, d.size - srcPos)
        calls += 1
        callSizes.add(n)
        for (i in 0..n) {
            buf.add(d[srcPos + i])
        }
        srcPos += n
        n
    }
    func readByteM(): Int64 {
        if (buf.size == 0) {
            let got = fill()
            if (got == 0) {
                return -1
            }
        }
        let v = buf[0]
        buf.remove(0..1)
        return Int64(v)
    }
    func readM(k: Int64): Int64 {
        var served = 0
        while (served < k) {
            if (buf.size == 0) {
                let got = fill()
                if (got == 0) {
                    break
                }
            }
            let take = minM(buf.size, k - served)
            for (_ in 0..take) {
                buf.remove(0..1)
            }
            served += take
        }
        served
    }
    func seekBeginM(p: Int64): Int64 {
        if (p < 0) {
            return -2
        }
        while (buf.size > 0) {
            buf.remove(0..1)
        }
        srcPos = p
        p
    }
    func resetM(data2: Array<Byte>): Unit {
        d = data2
        srcPos = 0
        while (buf.size > 0) {
            buf.remove(0..1)
        }
        calls = 0
        callSizes = ArrayList<Int64>()
    }
    func lengthM(): Int64 {
        d.size
    }
    func remainM(): Int64 {
        d.size - srcPos
    }
}

func minM(a: Int64, b: Int64): Int64 {
    if (a < b) {
        a
    } else {
        b
    }
}

func strSizesM(sizes: ArrayList<Int64>): String {
    var s = "["
    for (x in sizes.toArray()) {
        s += "${x},"
    }
    s + "]"
}

var mismatches8 = 0

func expectM(cond: Bool, tag: String): Unit {
    if (!cond) {
        mismatches8 += 1
        println("MISMATCH ${tag}")
    }
}

func drain8(s: BufferedInputStream<CountingSrc8>): String {
    var acc = ArrayList<Byte>()
    while (true) {
        let b = Array<Byte>(8, repeat: 0)
        let k = s.read(b)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc.add(b[i])
        }
    }
    String.fromUtf8(acc.toArray())
}

main(): Int64 {
    let A = "0123456789ABCDEFGHIJKLMNOPQRSTUV".toArray()
    let B = "wxyz".toArray()
    let src = CountingSrc8(A)
    let bis = BufferedInputStream(src, 6)
    var m = ModelBis(A, 6)

    let b1 = Array<Byte>(5, repeat: 0)
    let n1 = bis.read(b1)
    let n1m = m.readM(5)
    expectM(n1 == n1m, "r1 n=${n1}/${n1m}")
    expectM(src.calls == m.calls, "r1 calls=${src.calls}/${m.calls}")
    expectM(strSizesM(src.callSizes) == strSizesM(m.callSizes),
        "r1 sizes=${strSizesM(src.callSizes)}/${strSizesM(m.callSizes)}")

    let rb = bis.readByte()
    let rbm = m.readByteM()
    expectM(rb == Some(UInt8(rbm)) || (rb == None && rbm == -1), "rb ${rb}/${rbm}")
    expectM(src.calls == m.calls, "rb calls=${src.calls}/${m.calls}")

    let b2 = Array<Byte>(10, repeat: 0)
    let n2 = bis.read(b2)
    let n2m = m.readM(10)
    expectM(n2 == n2m, "r2 n=${n2}/${n2m}")
    expectM(src.calls == m.calls, "r2 calls=${src.calls}/${m.calls}")
    expectM(strSizesM(src.callSizes) == strSizesM(m.callSizes),
        "r2 sizes=${strSizesM(src.callSizes)}/${strSizesM(m.callSizes)}")

    var acc = ArrayList<Byte>()
    for (x in b1) {
        acc.add(x)
    }
    if (let Some(v) <- rb) {
        acc.add(v)
    }
    for (x in b2) {
        acc.add(x)
    }
    let gotPrefix = acc.toArray()
    expectM(gotPrefix.size == 16, "prefix len=${gotPrefix.size}")
    var prefixOk = true
    for (i in 0..16) {
        if (gotPrefix[i] != A[i]) {
            prefixOk = false
        }
    }
    expectM(prefixOk, "prefix content")

    let ret = bis.seek(SeekPosition.Begin(4))
    let retm = m.seekBeginM(4)
    expectM(ret == retm, "seek ret=${ret}/${retm}")
    expectM(src.calls == m.calls, "seek calls=${src.calls}/${m.calls}")
    expectM(bis.position == m.srcPos, "seek pos=${bis.position}/${m.srcPos}")

    let b3 = Array<Byte>(3, repeat: 0)
    let n3 = bis.read(b3)
    let n3m = m.readM(3)
    expectM(n3 == n3m, "r3 n=${n3}/${n3m}")
    expectM(bis.position == m.srcPos, "r3 pos=${bis.position}/${m.srcPos}")

    let srcB = CountingSrc8(B)
    bis.reset(srcB)
    m.resetM(B)
    let b4 = Array<Byte>(4, repeat: 0)
    let n4 = bis.read(b4)
    let n4m = m.readM(4)
    expectM(n4 == n4m, "r4 n=${n4}/${n4m}")
    expectM(bis.length == m.lengthM(), "r4 len=${bis.length}/${m.lengthM()}")

    let got4 = drain8(bis)
    expectM(m.remainM() == 0, "")
    expectM(got4 == "", "r5 got=${got4}")

    if (mismatches8 > 0) {
        println("FAIL bis-model-diff mismatches=${mismatches8}")
        return 1
    }
    println("PASS bis-model-diff")
    return 0
}
