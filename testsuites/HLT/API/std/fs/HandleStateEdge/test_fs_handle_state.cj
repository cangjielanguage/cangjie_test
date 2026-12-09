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
    let dir = "./hlt_hs_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

@When[os == "Windows"]
@Test
class TestFsHandleState {
    @TestCase
    func doubleCloseIdempotent(): Unit {
        let dir = newScratch("dc")
        let f = File.create("${dir}/a.txt")
        f.close()
        let r = probeUnit { => f.close() }
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
    }

    @TestCase
    func seekNegativeThrows(): Unit {
        let dir = newScratch("negseek")
        File.writeTo("${dir}/a.txt", [1, 2, 3])
        let s = File("${dir}/a.txt", OpenMode.ReadWrite)
        let r = probeUnit { => s.seek(SeekPosition.Begin(-1)) }
        s.close()
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
    }

    @TestCase
    func sparseWriteBeyondEof(): Unit {
        let dir = newScratch("sparse")
        File.writeTo("${dir}/a.txt", [1])
        let s = File("${dir}/a.txt", OpenMode.ReadWrite)
        s.seek(SeekPosition.Begin(1000))
        s.write([65])
        let len = s.length
        s.seek(SeekPosition.Begin(999))
        let buf: Array<Byte> = [9]
        let n = s.read(buf)
        let b = buf[0]
        s.close()
        let _ = remove(dir, recursive: true)
        @Expect(len, 1001)
        @Expect(n, 1)
        @Expect(b, 0)
    }

    @TestCase
    func setLengthBeyond32Bit(): Unit {
        let dir = newScratch("big")
        File.writeTo("${dir}/a.txt", [1])
        let s = File("${dir}/a.txt", OpenMode.ReadWrite)
        let r1 = probeUnit { => s.setLength(2147483648) }
        let len1 = s.length
        let r2 = probeUnit { => s.setLength(4294967297) }
        let len2 = s.length
        let r3 = probeUnit { => s.setLength(4) }
        let len3 = s.length
        s.close()
        let _ = remove(dir, recursive: true)
        @Expect(r1, "NO-THROW")
        @Expect(len1, 2147483648)
        @Expect(r2, "NO-THROW")
        @Expect(len2, 4294967297)
        @Expect(r3, "NO-THROW")
        @Expect(len3, 4)
    }

    @TestCase
    func lengthLiveUnderExternalTruncation(): Unit {
        let dir = newScratch("live")
        File.writeTo("${dir}/a.txt", [88, 89, 90])
        let a = File("${dir}/a.txt", OpenMode.ReadWrite)
        let b = File("${dir}/a.txt", OpenMode.Write)
        let len = a.length
        a.seek(SeekPosition.Begin(0))
        a.write([65])
        a.close()
        b.close()
        let final = File.readFrom("${dir}/a.txt")
        let _ = remove(dir, recursive: true)
        @Expect(len, 0)
        @Expect(final == [65], true)
    }

    @TestCase
    func removeAndRenameOpenFileAllowed(): Unit {
        let dir = newScratch("openrm")
        File.writeTo("${dir}/a.txt", [1])
        let ro = File("${dir}/a.txt", OpenMode.Read)
        let rr = probeUnit { => rename("${dir}/a.txt", to: "${dir}/b.txt") }
        let renamed = exists("${dir}/b.txt")
        let rm = probeUnit { => remove("${dir}/b.txt") }
        let gone = !exists("${dir}/b.txt")
        ro.close()
        let _ = remove(dir, recursive: true)
        @Expect(rr, "NO-THROW")
        @Expect(renamed, true)
        @Expect(rm, "NO-THROW")
        @Expect(gone, true)
    }

    @TestCase
    func externalGrowLengthLive(): Unit {
        let dir = newScratch("grow")
        File.writeTo("${dir}/a.txt", [1, 2, 3])
        let ro = File("${dir}/a.txt", OpenMode.Read)
        File.writeTo("${dir}/a.txt", [1, 2, 3, 4, 5, 6, 7])
        let len = ro.length
        ro.close()
        let _ = remove(dir, recursive: true)
        @Expect(len, 7)
    }

    @TestCase
    func handleStormCloseRecovery(): Unit {
        let dir = newScratch("storm")
        File.writeTo("${dir}/a.txt", Array<Byte>(64, repeat: 7))
        let handles = ArrayList<File>()
        var exhausted = false
        for (i in 0..2000) {
            let ok = probeUnit { =>
                let f = File("${dir}/a.txt", OpenMode.Read)
                handles.add(f)
            }
            if (ok != "NO-THROW") { exhausted = true; break }
        }
        var closeErrs = 0
        for (h in handles) {
            if (probeUnit { => h.close() } != "NO-THROW") { closeErrs += 1 }
        }
        var recovered = 0
        for (i in 0..5) {
            if (probeUnit { => let f = File("${dir}/a.txt", OpenMode.Read); f.close() } == "NO-THROW") { recovered += 1 }
        }
        let _ = remove(dir, recursive: true)
        @Expect(exhausted, false)
        @Expect(closeErrs, 0)
        @Expect(recovered, 5)
    }

    @TestCase
    func dirAsFileAllChannelsCleanRefusal(): Unit {
        let dir = newScratch("dirfile")
        Directory.create("${dir}/d1", recursive: true)
        File.writeTo("${dir}/d1/inside.txt", [1])
        let b1 = probeUnit { => let f = File("${dir}/d1", OpenMode.Read); f.close() }
        let b2 = probeUnit { => let f = File("${dir}/d1", OpenMode.ReadWrite); f.close() }
        let b3 = probeUnit { => File.readFrom("${dir}/d1") }
        let b4 = probeUnit { => File.appendTo("${dir}/d1", [1]) }
        let childIntact = try { File.readFrom("${dir}/d1/inside.txt") == [1] } catch (e: Exception) { false }
        let _ = remove(dir, recursive: true)
        @Expect(b1.contains("FSException"), true)
        @Expect(b2.contains("FSException"), true)
        @Expect(b3.contains("FSException"), true)
        @Expect(b4.contains("FSException"), true)
        @Expect(childIntact, true)
    }
}
