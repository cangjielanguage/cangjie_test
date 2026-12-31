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

import std.process.*
import std.sync.*
import std.time.*

var failures = 0

func check(name: String, ok: Bool, detail: String): Unit {
    if (ok) {
        println("PASS ${name} ${detail}")
    } else {
        println("FAIL ${name} ${detail}")
        failures += 1
    }
}

func tmpC(name: String): String {
    "${getTempDirectory().join("cjhunt_cf_${name}")}"
}

func drainC(f: File): String {
    var acc = ArrayList<Byte>()
    while (true) {
        let buf = Array<Byte>(64, repeat: 0)
        let k = f.read(buf)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc.add(buf[i])
        }
    }
    String.fromUtf8(acc.toArray())
}

func shapeC(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW|${e.message}"
    }
}

main(): Int64 {
    let p1 = tmpC("m1.txt")
    let _ = removeIfExists(p1)
    let f1 = File(p1, ReadWrite)
    let bb1 = ByteBuffer()
    let m1 = MultiOutputStream([f1, bb1])
    m1.write("shared-payload".toArray())
    m1.flush()
    f1.seek(SeekPosition.Begin(0))
    let fileGot = drainC(f1)
    check("cf-m1-multi-file-bb-parity", fileGot == "shared-payload" && String.fromUtf8(readToEnd(bb1)) == "shared-payload",
        "file=${fileGot}")
    f1.close()

    let p2 = tmpC("m2.txt")
    let p3 = tmpC("m3.txt")
    let _ = removeIfExists(p2)
    let _ = removeIfExists(p3)
    let g1 = File(p2, ReadWrite)
    let g2 = File(p3, ReadWrite)
    let m2 = MultiOutputStream([g1, g2])
    m2.write("grow-both".toArray())
    m2.flush()
    check("cf-m2-multi-two-files", g1.length == 9 && g2.length == 9,
        "l1=${g1.length} l2=${g2.length}")
    g1.close()
    g2.close()

    let pDead = tmpC("dead.txt")
    let _ = removeIfExists(pDead)
    let dF = File(pDead, OpenMode.Write)
    dF.close()
    let dead = File(pDead, OpenMode.Read)
    dead.close()
    let bbLive = ByteBuffer()
    let m3 = MultiOutputStream([dead, bbLive])
    let rd3 = shapeC {
        m3.write("x".toArray())
        m3.flush()
    }
    obsprintln("cf-m3-dead-target", "probe=${rd3}")
    check("cf-m3-dead-no-crash", true, "probe=${rd3}")
    let _ = removeIfExists(pDead)

    let pc1 = tmpC("c1.txt")
    let pc2 = tmpC("c2.txt")
    let pc3 = tmpC("c3.txt")
    for (pc in [pc1, pc2, pc3]) {
        let _ = removeIfExists(pc)
    }
    let w1 = File(pc1, OpenMode.Write)
    w1.write("aaa".toArray())
    w1.close()
    let w2 = File(pc2, OpenMode.Write)
    w2.write("bbb".toArray())
    w2.close()
    let w3 = File(pc3, OpenMode.Write)
    w3.write("ccc".toArray())
    w3.close()
    let r1 = File(pc1, OpenMode.Read)
    let r2 = File(pc2, OpenMode.Read)
    let r3 = File(pc3, OpenMode.Read)
    let ch = ChainedInputStream([r1, r2, r3])
    let first = Array<Byte>(3, repeat: 0)
    let k1 = ch.read(first)
    check("cf-c1-chained-files-percall", k1 == 3 && String.fromUtf8(first) == "aaa",
        "k1=${k1}")
    var rest = ArrayList<Byte>()
    while (true) {
        let buf = Array<Byte>(16, repeat: 0)
        let k = ch.read(buf)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            rest.add(buf[i])
        }
    }
    check("cf-c1-chained-files-drain", String.fromUtf8(rest.toArray()) == "bbbccc",
        "rest=${String.fromUtf8(rest.toArray())}")
    r1.close()
    r2.close()
    r3.close()

    let pm = tmpC("mix.txt")
    let _ = removeIfExists(pm)
    let fw = File(pm, OpenMode.Write)
    fw.write("file-part;".toArray())
    fw.close()
    let fr = File(pm, OpenMode.Read)
    let inputs = ArrayList<InputStream>()
    inputs.add(fr)
    inputs.add(ByteBuffer("bb-part".toArray()))
    let chMix = ChainedInputStream(inputs.toArray())
    var accMix = ArrayList<Byte>()
    while (true) {
        let buf = Array<Byte>(64, repeat: 0)
        let k = chMix.read(buf)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            accMix.add(buf[i])
        }
    }
    check("cf-c2-chained-mixed", String.fromUtf8(accMix.toArray()) == "file-part;bb-part",
        "got=${String.fromUtf8(accMix.toArray())}")
    fr.close()
    let _ = removeIfExists(pm)

    let pd = tmpC("cp.txt")
    let _ = removeIfExists(pd)
    let dstF = File(pd, ReadWrite)
    let n1 = copy(ByteBuffer("copy-into-file".toArray()), to: dstF)
    check("cf-cp1-copy-into-file", n1 == 14 && dstF.length == 14, "n=${n1} len=${dstF.length}")
    dstF.seek(SeekPosition.Begin(0))
    let dstB = ByteBuffer()
    let n2 = copy(dstF, to: dstB)
    check("cf-cp2-copy-file-to-bb", n2 == 14 && String.fromUtf8(readToEnd(dstB)) == "copy-into-file",
        "n=${n2}")
    dstF.close()
    let _ = removeIfExists(pd)

    let ps = tmpC("sw.txt")
    let _ = removeIfExists(ps)
    let back = File(ps, ReadWrite)
    let bos = BufferedOutputStream(back, 4)
    let sw = StringWriter(bos)
    sw.write("disk-backed-writer")
    sw.flush()
    bos.flush()
    back.seek(SeekPosition.Begin(0))
    let swGot = drainC(back)
    check("cf-sw1-sw-bos-file", swGot == "disk-backed-writer", "got=${swGot}")
    back.close()
    let _ = removeIfExists(ps)

    println("failures=${failures}")
    return failures
}

func obsprintln(name: String, detail: String) {
    println("OBS ${name} ${detail}")
}
