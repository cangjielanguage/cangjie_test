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

import std.fs.*
import std.io.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

func probeUnit(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

func newScratch(name: String): String {
    let dir = "./hlt_fx_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

@Test
class TestFsFileExtras {
    @TestCase
    func appendModeAppendsAndCreates(): Unit {
        let dir = newScratch("app")
        let f = "${dir}/a.txt"
        File.writeTo(f, [65, 66])
        let ap = File(f, OpenMode.Append)
        ap.write([67])
        ap.close()
        let back = File.readFrom(f)
        let r = probeUnit { => let g = File("${dir}/new.txt", OpenMode.Append); g.write([1]); g.close() }
        let created = File.readFrom("${dir}/new.txt") == [1]
        let _ = remove(dir, recursive: true)
        @Expect(back == [65, 66, 67], true)
        @Expect(r, "NO-THROW")
        @Expect(created, true)
    }

    @TestCase
    func setLengthShrinkAndGrow(): Unit {
        let dir = newScratch("len")
        let f = "${dir}/a.txt"
        File.writeTo(f, [88, 89, 90, 91])
        let s = File(f, OpenMode.ReadWrite)
        let r1 = probeUnit { => s.setLength(2) }
        let len2 = s.length
        let shrunk = File.readFrom(f) == [88, 89]
        let r2 = probeUnit { => s.setLength(6) }
        let len6 = s.length
        let grown = File.readFrom(f).size
        s.close()
        let _ = remove(dir, recursive: true)
        @Expect(r1, "NO-THROW")
        @Expect(len2, 2)
        @Expect(shrunk, true)
        @Expect(r2, "NO-THROW")
        @Expect(len6, 6)
        @Expect(grown, 6)
    }

    @TestCase
    func readAtEofReturnsZero(): Unit {
        let dir = newScratch("eof")
        let f = "${dir}/a.txt"
        File.writeTo(f, [1])
        let rf = File(f, OpenMode.Read)
        let buf: Array<Byte> = [0, 0]
        let n1 = rf.read(buf)
        let n2 = rf.read(buf)
        rf.close()
        let _ = remove(dir, recursive: true)
        @Expect(n1, 1)
        @Expect(n2, 0)
    }

    @TestCase
    func writeToTruncatesExisting(): Unit {
        let dir = newScratch("wt")
        let f = "${dir}/a.txt"
        File.writeTo(f, [1, 2, 3, 4, 5])
        File.writeTo(f, [9])
        let back = File.readFrom(f)
        let _ = remove(dir, recursive: true)
        @Expect(back == [9], true)
    }

    @TestCase
    func emptyArrayRoundtrip(): Unit {
        let dir = newScratch("emp")
        let f = "${dir}/e.txt"
        File.writeTo(f, Array<Byte>())
        let ok = exists(f)
        let sz = File.readFrom(f).size
        let _ = remove(dir, recursive: true)
        @Expect(ok, true)
        @Expect(sz, 0)
    }

    @TestCase
    func flushVisibleBeforeClose(): Unit {
        let dir = newScratch("flush")
        let f = "${dir}/a.txt"
        let w = File(f, OpenMode.Write)
        w.write([71, 72])
        let r = probeUnit { => w.flush() }
        let visible = try { File.readFrom(f) == [71, 72] } catch (e: Exception) { false }
        w.close()
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(visible, true)
    }

    @TestCase
    func writeOnReadHandleThrows(): Unit {
        let dir = newScratch("ronly")
        File.writeTo("${dir}/a.txt", [1])
        let ro = File("${dir}/a.txt", OpenMode.Read)
        let r = probeUnit { => ro.write([1]) }
        ro.close()
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
    }

    @TestCase
    func instanceCanWriteReflectsMode(): Unit {
        let dir = newScratch("mode")
        File.writeTo("${dir}/a.txt", [1])
        let ro = File("${dir}/a.txt", OpenMode.Read)
        let fr = ro.canRead()
        let fw = ro.canWrite()
        ro.close()
        let fileWritable = FileInfo("${dir}/a.txt").canWrite()
        let _ = remove(dir, recursive: true)
        @Expect(fr, true)
        @Expect(fw, false)
        @Expect(fileWritable, true)
    }

    @TestCase
    func realIoBeyondTwoGig(): Unit {
        let dir = newScratch("big")
        let f = "${dir}/big.bin"
        let off: Int64 = 2147483748
        let bw = File(f, OpenMode.ReadWrite)
        let r1 = probeUnit { => bw.setLength(off + 1) }
        bw.seek(SeekPosition.Begin(off))
        bw.write([66])
        bw.close()
        let br = File(f, OpenMode.Read)
        let len = br.length
        br.seek(SeekPosition.Begin(off))
        let buf: Array<Byte> = [0]
        let n = br.read(buf)
        let b = buf[0]
        br.close()
        let infoSize = FileInfo(f).size
        let _ = remove(f)
        let _ = remove(dir, recursive: true)
        @Expect(r1, "NO-THROW")
        @Expect(len, off + 1)
        @Expect(n, 1)
        @Expect(b, 66)
        @Expect(infoSize, off + 1)
    }

    @TestCase
    func appendSparseHoleCorruption(): Unit {
        let dir = newScratch("hole")
        let f = "${dir}/a.txt"
        File.writeTo(f, [48, 49, 50, 51, 52, 53, 54, 55, 56, 57])
        let h = File(f, OpenMode.Append)
        File.writeTo(f, [1, 2, 3])
        h.write([88])
        h.close()
        let c = File.readFrom(f)
        let _ = remove(dir, recursive: true)
        @Expect(c.size, 4)
        @Expect(c == [1, 2, 3, 88], true)
    }

    @TestCase
    func appendCursorFollowsFileGrowth(): Unit {
        let dir = newScratch("appc")
        let f = "${dir}/a.txt"
        File.writeTo(f, Array<Byte>())
        let blkA: Array<Byte> = [65, 65, 65, 65, 65, 65, 65, 65]
        let blkB: Array<Byte> = [66, 66, 66, 66, 66, 66, 66, 66]
        let h1 = File(f, OpenMode.Append)
        let h2 = File(f, OpenMode.Append)
        h1.write(blkA)
        h2.write(blkB)
        h1.close()
        h2.close()
        let content = File.readFrom(f)
        let _ = remove(dir, recursive: true)
        @Expect(content.size, 16)
    }

    @TestCase
    func concurrentAppendNoDataLoss(): Unit {
        let dir = newScratch("appn")
        let f = "${dir}/a.txt"
        let blkA: Array<Byte> = [65, 65, 65, 65, 65, 65, 65, 65]
        let blkB: Array<Byte> = [66, 66, 66, 66, 66, 66, 66, 66]
        File.writeTo(f, Array<Byte>())
        let futures = ArrayList<Future<Int64>>()
        for (t in 0..2) {
            let isA = t == 0
            futures.add(spawn {
                let h = File(f, OpenMode.Append)
                var n = 0
                for (i in 0..100) {
                    h.write(if (isA) { blkA } else { blkB })
                    n += 1
                }
                h.close()
                n
            })
        }
        var total = 0
        for (fu in futures) { total += fu.get() }
        let len = File.readFrom(f).size
        let _ = remove(dir, recursive: true)
        @Expect(total, 200)
        @Expect(len, 1600)
    }
}
