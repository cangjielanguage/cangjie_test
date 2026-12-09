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

func strOfM(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func runeToStr(o: Option<Rune>): Option<String> {
    if (let Some(r) <- o) {
        return Some(r.toString())
    }
    None
}

func bytesToOptStr(o: Option<Array<Byte>>): Option<String> {
    if (let Some(b) <- o) {
        return Some(strOfM(b))
    }
    None
}

func byteToOptStr(o: Option<Byte>): Option<String> {
    if (let Some(b) <- o) {
        return Some(strOfM([b]))
    }
    None
}

class SrModelM {
    let corpus: Array<Byte>
    public var pos: Int64 = 0
    init(corpus: Array<Byte>) {
        this.corpus = corpus
    }
    func readM(): Option<Byte> {
        if (pos >= corpus.size) {
            return None
        }
        let b = corpus[pos]
        pos += 1
        Some(b)
    }
    func readlnM(): Option<Array<Byte>> {
        if (pos >= corpus.size) {
            return None
        }
        let start = pos
        var i = pos
        while (i < corpus.size) {
            let c = corpus[i]
            if (c == 10) { // \n
                pos = i + 1
                return Some(corpus.slice(start, i - start))
            }
            if (c == 13) { // \r
                if (i + 1 < corpus.size && corpus[i + 1] == 10) {
                    pos = i + 2
                } else {
                    pos = i + 1
                }
                return Some(corpus.slice(start, i - start))
            }
            i += 1
        }
        pos = corpus.size
        return Some(corpus.slice(start, corpus.size - start))
    }
    func readUntilM(d: Byte): Option<Array<Byte>> {
        if (pos >= corpus.size) {
            return None
        }
        let start = pos
        var i = pos
        while (i < corpus.size) {
            if (corpus[i] == d) {
                pos = i + 1
                return Some(corpus.slice(start, i + 1 - start))
            }
            i += 1
        }
        pos = corpus.size
        return Some(corpus.slice(start, corpus.size - start))
    }
    static func splitAll(corpus: Array<Byte>): ArrayList<String> {
        let lines = ArrayList<String>()
        let m = SrModelM(corpus)
        while (true) {
            let l = m.readlnM()
            if (l == None) {
                break
            }
            lines.add(strOfM(l.getOrThrow()))
        }
        lines
    }
}

func genCorpusM(seed: Int64): Array<Byte> {
    var s = (seed * 7919 + 13) & 0x7FFFFFFF
    var acc = ArrayList<Byte>()
    let target: Int64 = 30 + (s % 40)
    while (acc.size < target) {
        s = (s * 1103515245 + 12345) & 0x7FFFFFFF
        let kind = s % 10
        if (kind < 6) {
            acc.add(UInt8(97 + (s >> 3) % 26)) // 'a'..'z'
        } else if (kind < 8) {
            acc.add(UInt8(83)) // 'S' (readUntil target)
        } else if (kind == 8) {
            acc.add(UInt8(10)) // \n
        } else {
            acc.add(UInt8(13)) // \r
        }
    }
    var hasS = false
    for (b in acc) {
        if (b == 83) {
            hasS = true
        }
    }
    if (!hasS && acc.size > 0) {
        acc[acc.size / 2] = UInt8(83)
    }
    acc.toArray()
}

func runSrDiffM(seed: Int64, ops: Int64): Int64 {
    var s = (seed * 104729 + 7) & 0x7FFFFFFF
    var mismatches = 0
    let corpus = genCorpusM(seed)
    let sr = StringReader(ByteBuffer(corpus))
    let m = SrModelM(corpus)
    for (op in 0..ops) {
        s = (s * 1103515245 + 12345) & 0x7FFFFFFF
        let choice = s % 100
        if (choice < 40) {
            let exp = m.readM()
            let act = sr.read()
            if (runeToStr(act) != byteToOptStr(exp)) {
                mismatches += 1
                println("DIV s${seed} op${op} READ")
                break
            }
        } else if (choice < 70) {
            let exp = m.readlnM()
            let act = sr.readln()
            if (act != bytesToOptStr(exp)) {
                mismatches += 1
                println("DIV s${seed} op${op} READLN")
                break
            }
        } else {
            let d: Byte = if (s % 2 == 0) { UInt8(83) } else { UInt8(122) }
            let exp = m.readUntilM(d)
            let act = sr.readUntil(if (d == 83) { r'S' } else { r'z' })
            if (act != bytesToOptStr(exp)) {
                mismatches += 1
                println("DIV s${seed} op${op} READUNTIL d=${d}")
                break
            }
        }
    }
    mismatches
}

func linesParityM(seed: Int64): Bool {
    let corpus = genCorpusM(seed)
    let sr = StringReader(ByteBuffer(corpus))
    let actual = ArrayList<String>()
    for (line in sr.lines()) {
        actual.add(line)
    }
    let expected = SrModelM.splitAll(corpus)
    let a = actual.toArray()
    let e = expected.toArray()
    if (a.size != e.size) {
        println("DIV s${seed} LINES-COUNT actual=${a.size} model=${e.size}")
        return false
    }
    for (i in 0..a.size) {
        if (a[i] != e[i]) {
            println("DIV s${seed} LINES i=${i}")
            return false
        }
    }
    true
}

var failuresM = 0

func checkM(name: String, ok: Bool, detail: String): Unit {
    if (ok) {
        println("PASS ${name} ${detail}")
    } else {
        println("FAIL ${name} ${detail}")
        failuresM += 1
    }
}

main(): Int64 {
    let seeds: Array<Int64> = [1, 42, 999]
    var total = 0
    for (seed in seeds) {
        total += runSrDiffM(seed, 300)
    }
    checkM("sr-model-diff", total == 0, "divergences=${total} seeds=${seeds.size} x300")

    var parityOk = true
    for (seed in seeds) {
        if (!linesParityM(seed)) {
            parityOk = false
        }
    }
    checkM("sr-lines-parity", parityOk, "seeds=${seeds.size}")

    let srA = StringReader(ByteBuffer("a\r\nb\rc".toArray()))
    checkM("sr-crlf-cr", srA.readln() == Some("a") && srA.readln() == Some("b") &&
        srA.readln() == Some("c"), "newline family")
    let srB = StringReader(ByteBuffer("x\n\ny".toArray()))
    checkM("sr-empty-line", srB.readln() == Some("x") && srB.readln() == Some("") &&
        srB.readln() == Some("y"), "empty line preserved")
    return failuresM
}
