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
import std.time.*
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
    let dir = "./hlt_fi_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

@Test
class TestFsFileInfo {
    @TestCase
    func metaBasics(): Unit {
        let dir = newScratch("meta")
        let f = "${dir}/meta.txt"
        let data: Array<Byte> = [1, 2, 3, 4]
        File.writeTo(f, data)
        let info = FileInfo(f)
        @Expect(info.size, 4)
        @Expect(info.name, "meta.txt")
        @Expect(info.isRegular(), true)
        @Expect(info.isDirectory(), false)
        let pn = match (info.parentDirectory) {
            case Some(p) => p.name
            case None => "<none>"
        }
        let wantParent = Path(dir).fileName
        let _ = remove(dir, recursive: true)
        @Expect(pn, wantParent)
    }

    @TestCase
    func metaLiveUpdate(): Unit {
        let dir = newScratch("live")
        let f = "${dir}/a.txt"
        File.writeTo(f, [1, 2, 3, 4])
        let info = FileInfo(f)
        File.writeTo(f, [5])
        let sz = info.size
        let _ = remove(dir, recursive: true)
        @Expect(sz, 1)
    }

    @TestCase
    func writableRoundtrip(): Unit {
        let dir = newScratch("w")
        let f = "${dir}/a.txt"
        File.writeTo(f, [1])
        let info = FileInfo(f)
        let set1 = info.setWritable(false)
        let ro = info.isReadOnly()
        let set2 = info.setWritable(true)
        let rw = info.isReadOnly()
        let _ = remove(dir, recursive: true)
        @Expect(set1, true)
        @Expect(ro, true)
        @Expect(set2, true)
        @Expect(rw, false)
    }

    @TestCase
    func eqSamePathTrue(): Unit {
        let dir = newScratch("eq1")
        let f = "${dir}/a.txt"
        File.writeTo(f, [1])
        let eq = FileInfo(f) == FileInfo(f)
        let _ = remove(dir, recursive: true)
        @Expect(eq, true)
    }

    @TestCase
    func eqDifferentFilesFalse(): Unit {
        let dir = newScratch("eq2")
        let f1 = "${dir}/a.txt"
        let f2 = "${dir}/b.txt"
        File.writeTo(f1, [1])
        File.writeTo(f2, [1])
        let eq = FileInfo(f1) == FileInfo(f2)
        let _ = remove(dir, recursive: true)
        @Expect(eq, false)
    }

    @TestCase
    func fileInfoPropMatches(): Unit {
        let dir = newScratch("prop")
        let f = "${dir}/a.txt"
        File.writeTo(f, [1])
        let fh = File(f, OpenMode.Read)
        let eq = fh.info == FileInfo(f)
        fh.close()
        let _ = remove(dir, recursive: true)
        @Expect(eq, true)
    }

    @TestCase
    func hardlinkDataShared(): Unit {
        let dir = newScratch("hldata")
        let src = "${dir}/src.txt"
        let lnk = "${dir}/hard.txt"
        File.writeTo(src, [76, 78])
        let hr = probeUnit { => HardLink.create(lnk, to: src) }
        var shared = false
        var writeThrough = false
        if (hr == "NO-THROW") {
            let w = File(lnk, OpenMode.Write)
            w.write([77, 77])
            w.close()
            shared = File.readFrom(lnk) == [77, 77]
            writeThrough = File.readFrom(src) == [77, 77]
        }
        let _ = remove(dir, recursive: true)
        @Expect(hr, "NO-THROW")
        @Expect(shared, true)
        @Expect(writeThrough, true)
    }

    @TestCase
    func fileInfoMissingThrows(): Unit {
        let r = probeUnit { => FileInfo("./no_such_dir_xyz/nope.txt") }
        @Expect(r.contains("FSException"), true)
    }

    @TestCase
    func eqCrossPathHardlinkSameFile(): Unit {
        let dir = newScratch("hl")
        let src = "${dir}/src.txt"
        let lnk = "${dir}/hard.txt"
        File.writeTo(src, [76, 78])
        let hr = probeUnit { => HardLink.create(lnk, to: src) }
        var sameData = false
        var identityEq = false
        if (hr == "NO-THROW") {
            sameData = File.readFrom(lnk) == File.readFrom(src)
            identityEq = FileInfo(lnk) == FileInfo(src)
        }
        let _ = remove(dir, recursive: true)
        @Expect(hr, "NO-THROW")
        @Expect(sameData, true)
        @Expect(identityEq, true)
    }

    @TestCase
    func fileInfoEqAcrossSpellings(): Unit {
        let dir = newScratch("eqspell")
        File.writeTo("${dir}/f.txt", [5])
        Directory.create("${dir}/zz")
        let absDir = canonicalize(dir).toString()
        let relVsAbs = FileInfo("${dir}/f.txt") == FileInfo("${absDir}\\f.txt")
        let dotSpelled = FileInfo("${dir}/f.txt") == FileInfo("${absDir}\\.\\f.txt")
        let dotFolded = FileInfo("${dir}/f.txt") == FileInfo("${absDir}\\zz\\..\\f.txt")
        let _ = remove(dir, recursive: true)
        @Expect(relVsAbs, true)
        @Expect(dotSpelled, true)
        @Expect(dotFolded, true)
    }

    @TestCase
    func timestampSubsecondPreserved(): Unit {
        let dir = newScratch("ts")
        var guard = 0
        while (guard < 40) {
            let t = DateTime.now()
            if (t.nanosecond < 300_000_000) { break }
            sleep(Duration.millisecond * 50)
            guard += 1
        }
        File.writeTo("${dir}/o1.txt", [1])
        File.writeTo("${dir}/o2.txt", [2])
        let m1 = FileInfo("${dir}/o1.txt").lastModificationTime
        let m2 = FileInfo("${dir}/o2.txt").lastModificationTime
        let sameNs = m1.nanosecond == m2.nanosecond
        let _ = remove(dir, recursive: true)
        @Expect(m1 != m2, true)
        @Expect(sameNs, true)
    }

    @TestCase
    func creationTimeLeLastModified(): Unit {
        let dir = newScratch("cle")
        File.writeTo("${dir}/a.txt", [1])
        sleep(Duration.millisecond * 1200)
        File.writeTo("${dir}/a.txt", [2])
        let info = FileInfo("${dir}/a.txt")
        let ct = try { info.creationTime } catch (e: Exception) { info.creationTime }
        let lm = try { info.lastModificationTime } catch (e: Exception) { info.lastModificationTime }
        let _ = remove(dir, recursive: true)
        @Expect(ct <= lm, true)
    }

    @TestCase
    func dirMtimeMonotonicOnChildChange(): Unit {
        let dir = newScratch("dmt")
        Directory.create("${dir}/d1", recursive: true)
        let m0 = FileInfo("${dir}/d1").lastModificationTime
        sleep(Duration.millisecond * 1200)
        File.writeTo("${dir}/d1/x.txt", [1])
        let m1 = FileInfo("${dir}/d1").lastModificationTime
        let _ = remove(dir, recursive: true)
        @Expect(m1 >= m0, true)
    }
}
