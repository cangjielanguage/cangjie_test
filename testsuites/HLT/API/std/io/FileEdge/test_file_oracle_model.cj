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


var failures = 0

func check(name: String, ok: Bool, detail: String): Unit {
    if (ok) {
        println("PASS ${name} ${detail}")
    } else {
        println("FAIL ${name} ${detail}")
        failures += 1
    }
}

var prngFm: Int64 = 20261207

func rndFm(): Int64 {
    prngFm = ((prngFm & 0xFFFF) * 1103 + 12345) & 0x7FFFFFFF
    prngFm
}

class FileModel {
    var content = ArrayList<Byte>()
    public var pos: Int64 = 0
    func writeAt(arr: Array<Byte>): Int64 {
        let n = arr.size
        if (n == 0) {
            return pos
        }
        let end = pos + n
        while (content.size < end) {
            content.add(0)
        }
        for (i in 0..n) {
            content[pos + i] = arr[i]
        }
        pos = end
        end
    }
    func readInto(n: Int64): Array<Byte> {
        var k = content.size - pos
        if (k > n) {
            k = n
        }
        if (k < 0) {
            k = 0
        }
        var acc = ArrayList<Byte>()
        for (i in 0..k) {
            acc.add(content[pos + i])
        }
        pos += k
        acc.toArray()
    }
    func seekTo(p: Int64): Int64 {
        pos = p
        p
    }
    func length(): Int64 {
        content.size
    }
}

func arrVsList16(a: Array<Byte>, b: ArrayList<Byte>): Bool {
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

func drainFile16(f: File): Array<Byte> {
    var acc = ArrayList<Byte>()
    while (true) {
        let buf = Array<Byte>(256, repeat: 0)
        let k = f.read(buf)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc.add(buf[i])
        }
    }
    acc.toArray()
}

func tmpF16(name: String): String {
    "${getTempDirectory().join("cjhunt_fm_${name}")}"
}

func resetF16(p: String) {
    let _ = removeIfExists(p)
    let w = File(p, OpenMode.Write)
    w.close()
}

main(): Int64 {
    var aFail = 0
    for (seed in 1..=6) {
        prngFm = 20261200 + seed * 7919
        let p = tmpF16("m${seed}.txt")
        resetF16(p)
        let f = File(p, ReadWrite)
        let m = FileModel()
        var ok = true
        var badDetail = ""
        for (op in 0..200) {
            let r = rndFm() % 6
            if (r == 0 || r == 5) {
                let n = Int64(rndFm() % 9)
                var arr = ArrayList<Byte>()
                for (i in 0..n) {
                    arr.add(UInt8((rndFm() % 251) + 1))
                }
                let a = arr.toArray()
                m.writeAt(a)
                f.write(a)
            } else if (r == 1) {
                let n = Int64(rndFm() % 11) + 1
                let buf = Array<Byte>(n, repeat: 0)
                let got = f.read(buf)
                let mArr = m.readInto(n)
                if (got != mArr.size) {
                    ok = false
                    badDetail = "op${op} read k=${got} want=${mArr.size}"
                } else {
                    var byteBad = false
                    for (i in 0..mArr.size) {
                        if (buf[i] != mArr[i]) {
                            byteBad = true
                        }
                    }
                    if (byteBad) {
                        ok = false
                        badDetail = "op${op} read byte mismatch"
                    }
                }
            } else if (r == 2) {
                let target = rndFm() % (m.length() + 3)
                f.seek(SeekPosition.Begin(target))
                m.seekTo(target)
            } else if (r == 3) {
                let d = rndFm() % 5
                f.seek(SeekPosition.Current(d))
                m.seekTo(m.pos + d)
            } else {
                let d = rndFm() % 3
                let mp = m.length() - d
                if (mp < 0) {
                    m.seekTo(0)
                    f.seek(SeekPosition.Begin(0))
                } else {
                    f.seek(SeekPosition.End(-d))
                    m.seekTo(mp)
                }
            }
            if (!ok) {
                break
            }
            if (f.position != m.pos) {
                ok = false
                badDetail = "op${op} pos f=${f.position} m=${m.pos}"
                break
            }
            if (f.length != m.length()) {
                ok = false
                badDetail = "op${op} len f=${f.length} m=${m.length()}"
                break
            }
        }
        if (ok) {
            f.seek(SeekPosition.Begin(0))
            if (!arrVsList16(drainFile16(f), m.content)) {
                ok = false
                badDetail = "content mismatch"
            }
        }
        f.close()
        let _ = removeIfExists(p)
        if (!ok) {
            println("FAIL fm-model seed${seed} ${badDetail}")
            aFail += 1
        }
    }
    check("fm-model-single-handle", aFail == 0, "seeds=6 ops=200 divergences=${aFail}")

    let pB = tmpF16("hole.txt")
    resetF16(pB)
    let fB = File(pB, ReadWrite)
    fB.write("AB".toArray())
    let _ = fB.seek(SeekPosition.Begin(10))
    fB.write("XY".toArray())
    fB.flush()
    fB.seek(SeekPosition.Begin(0))
    let hole = drainFile16(fB)
    var holeOk = hole.size == 12 && hole[2] == 0 && hole[9] == 0 && hole[10] == 88 && hole[11] == 89
    check("fm-hole-zero-fill", holeOk, "len=${hole.size} (gap zero-filled, POSIX parity)")
    fB.close()
    let _ = removeIfExists(pB)

    var dFail = 0
    for (seed in 1..=4) {
        prngFm = 90210 + seed * 104729
        let pD = tmpF16("d${seed}.txt")
        resetF16(pD)
        let g1 = File(pD, ReadWrite)
        let g2 = File(pD, ReadWrite)
        let shared = ArrayList<Byte>()
        var pos1: Int64 = 0
        var pos2: Int64 = 0
        var ok = true
        var badDetail = ""
        for (op in 0..150) {
            let pick = rndFm() % 2
            let g = if (pick == 0) { g1 } else { g2 }
            let r = rndFm() % 5
            if (r == 0 || r == 1) {
                let n = Int64(rndFm() % 8)
                var arr = ArrayList<Byte>()
                for (i in 0..n) {
                    arr.add(UInt8((rndFm() % 251) + 1))
                }
                let a = arr.toArray()
                let end = (if (pick == 0) { pos1 } else { pos2 }) + n
                if (n > 0) {
                    while (shared.size < end) {
                        shared.add(0)
                    }
                    let base = if (pick == 0) { pos1 } else { pos2 }
                    for (i in 0..n) {
                        shared[base + i] = a[i]
                    }
                }
                if (pick == 0) {
                    pos1 = end
                    g1.write(a)
                } else {
                    pos2 = end
                    g2.write(a)
                }
            } else if (r == 2) {
                let target = rndFm() % (shared.size + 2)
                if (pick == 0) {
                    pos1 = target
                    g1.seek(SeekPosition.Begin(target))
                } else {
                    pos2 = target
                    g2.seek(SeekPosition.Begin(target))
                }
            } else {
                let n = Int64(rndFm() % 9) + 1
                let k = g.read(Array<Byte>(n, repeat: 0))
                let base = if (pick == 0) { pos1 } else { pos2 }
                var avail = shared.size - base
                if (avail < 0) {
                    avail = 0
                }
                var want = n
                if (want > avail) {
                    want = avail
                }
                if (k != want) {
                    ok = false
                    badDetail = "op${op} h${pick + 1} read k=${k} want=${want}"
                    break
                }
                if (pick == 0) {
                    pos1 = base + k
                } else {
                    pos2 = base + k
                }
            }
            if (g.position != (if (pick == 0) { pos1 } else { pos2 })) {
                ok = false
                badDetail = "op${op} h${pick + 1} pos mismatch"
                break
            }
            if (g1.length != shared.size || g2.length != shared.size) {
                ok = false
                badDetail = "op${op} len mismatch"
                break
            }
        }
        if (ok) {
            g1.seek(SeekPosition.Begin(0))
            if (!arrVsList16(drainFile16(g1), shared)) {
                ok = false
                badDetail = "content mismatch"
            }
        }
        g1.close()
        g2.close()
        let _ = removeIfExists(pD)
        if (!ok) {
            println("FAIL fm-dual seed${seed} ${badDetail}")
            dFail += 1
        }
    }
    check("fm-dual-handle-model", dFail == 0, "seeds=4 ops=150 divergences=${dFail}")

    let pR = tmpF16("rdeof.txt")
    resetF16(pR)
    let fR = File(pR, ReadWrite)
    fR.write("abcd".toArray())
    fR.seek(SeekPosition.Begin(2))
    let k1 = fR.read(Array<Byte>(10, repeat: 0))
    fR.seek(SeekPosition.Begin(100))
    let k2 = fR.read(Array<Byte>(10, repeat: 0))
    let posAfter = fR.position
    check("fm-rdeof-shapes", k1 == 2 && k2 == 0 && posAfter == 100, "k1=${k1} k2=${k2} pos=${posAfter}")
    fR.close()
    let _ = removeIfExists(pR)

    println("failures=${failures}")
    return failures
}
