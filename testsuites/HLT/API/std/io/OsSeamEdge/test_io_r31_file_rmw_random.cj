/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.io.*
import std.fs.*
import std.env.*
import std.random.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*


@Test
class TestIoR31FileRmwRandom {
    let p = "${getTempDirectory().join("cjhunt_hlt_rmw.txt")}"

    @BeforeAll
    func setup(): Unit {
        let _ = removeIfExists(p)
    }

    @AfterAll
    func cleanup(): Unit {
        let _ = removeIfExists(p)
    }

    @TestCase
    func rmwSeedBatch(): Unit {
        let seeds = [5, 17, 29, 101, 202, 404, 808, 1616]
        for (seed in seeds) {
            let _ = removeIfExists(p)
            let f = File(p, OpenMode.ReadWrite)
            let rng = Random(UInt64(seed))
            var model = ArrayList<Byte>()
            var modelPos: Int64 = 0
            var op = 0
            while (op < 120) {
                let kind = randRange(rng, 3)
                if (kind == 0) {
                    let pos = randRange(rng, model.size + 40)
                    let n = randRange(rng, 20) + 1
                    let _ = f.seek(SeekPosition.Begin(pos))
                    let payload = Array<Byte>(n, repeat: UInt8(65 + (op % 20)))
                    f.write(payload)
                    while (model.size < pos) {
                        model.add(UInt8(0))
                    }
                    var i = 0
                    while (i < n) {
                        if (pos + i < model.size) {
                            model[pos + i] = payload[i]
                        } else {
                            model.add(payload[i])
                        }
                        i += 1
                    }
                    modelPos = pos + n
                } else if (kind == 1) {
                    let readLen = randRange(rng, 20) + 1
                    let buf = Array<Byte>(readLen, repeat: UInt8(0))
                    let k = f.read(buf)
                    let remaining = model.size - modelPos
                    let expect = if (remaining < 0) { 0 } else if (readLen <= remaining) { readLen } else { remaining }
                    @Expect(k, expect)
                    modelPos += k
                } else {
                    @Expect(f.length, model.size)
                }
                op += 1
            }
            let _ = f.seek(SeekPosition.Begin(0))
            let content = readToEnd(f)
            f.close()
            @Expect(content.size, model.size)
            var i = 0
            while (i < model.size) {
                @Expect(content[i], model[i])
                i += 1
            }
        }
    }
}

func randRange(r: Random, hi: Int64): Int64 {
    let v = r.nextInt64()
    return (v >> 33) & 0x7FFFFFFF % hi
}

func readToEnd(f: File): ArrayList<Byte> {
    var acc = ArrayList<Byte>()
    while (true) {
        let buf = Array<Byte>(4096, repeat: UInt8(0))
        let k = f.read(buf)
        if (k == 0) { break }
        for (i in 0..k) { acc.add(buf[i]) }
    }
    acc
}
