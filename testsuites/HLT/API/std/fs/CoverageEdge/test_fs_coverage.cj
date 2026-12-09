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
import std.process.*
import std.time.*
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
    let dir = "./hlt_cov_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

class WalkCounter {
    var n = 0
}

class NameCollector {
    var names = ArrayList<String>()
}

@Test
class TestFsCoverage {
    @TestCase
    func seekCurrentRelative(): Unit {
        let dir = newScratch("cur")
        File.writeTo("${dir}/a.txt", [65, 66, 67, 68, 69, 70])
        let s = File("${dir}/a.txt", OpenMode.Read)
        s.seek(SeekPosition.Begin(1))
        s.seek(SeekPosition.Current(2))
        let buf: Array<Byte> = [0]
        s.read(buf)
        let b1 = buf[0]
        s.seek(SeekPosition.Current(-3))
        s.read(buf)
        let b2 = buf[0]
        let over = probeUnit { => s.seek(SeekPosition.Current(-100)) }
        s.close()
        let _ = remove(dir, recursive: true)
        @Expect(b1, 68)
        @Expect(b2, 66)
        @Expect(over.contains("FSException"), true)
    }

    @TestCase
    func lastAccessTimeSanity(): Unit {
        let dir = newScratch("lat")
        File.writeTo("${dir}/a.txt", [1])
        let info = FileInfo("${dir}/a.txt")
        let lat = info.lastAccessTime
        let ct = info.creationTime
        let _ = remove(dir, recursive: true)
        @Expect(lat >= ct, true)
    }

    @TestCase
    func walkStringOverload(): Unit {
        let dir = newScratch("walkstr")
        File.writeTo("${dir}/a.txt", [1])
        let counter = WalkCounter()
        Directory.walk("${dir}", { _: FileInfo => counter.n += 1; true })
        let _ = remove(dir, recursive: true)
        @Expect(counter.n, 1)
    }

    @TestCase
    func createTempStringOverloads(): Unit {
        let dir = newScratch("tmpstr")
        let r1 = probeUnit { => let _ = Directory.createTemp(dir) }
        let r2 = probeUnit { => let f = File.createTemp(dir); f.close() }
        let _ = remove(dir, recursive: true)
        @Expect(r1, "NO-THROW")
        @Expect(r2, "NO-THROW")
    }

    @TestCase
    func fileCreatePathOverload(): Unit {
        let dir = newScratch("crp")
        let r = probeUnit { => let f = File.create(Path("${dir}/a.txt")); f.close() }
        let made = exists("${dir}/a.txt")
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(made, true)
    }

    @TestCase
    func openModeToStringAndEquality(): Unit {
        @Expect(OpenMode.Read.toString(), "Read")
        @Expect(OpenMode.Append.toString(), "Append")
        @Expect(OpenMode.Read == OpenMode.Read, true)
        @Expect(OpenMode.Read != OpenMode.Write, true)
    }

    @TestCase
    func appendToMissingParentThrows(): Unit {
        let dir = newScratch("app")
        let r = probeUnit { => File.appendTo("${dir}/no_dir/x.txt", [1]) }
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
    }

    @TestCase
    func emptyBufferSemantics(): Unit {
        let dir = newScratch("empty")
        let f = "${dir}/c.txt"
        let e = File(f, OpenMode.ReadWrite)
        let w = probeUnit { => e.write(Array<Byte>()) }
        e.seek(SeekPosition.Begin(0))
        let rd = probeUnit { => e.read(Array<Byte>()) }
        e.close()
        let _ = remove(dir, recursive: true)
        @Expect(w, "NO-THROW")
        @Expect(rd.contains("IllegalArgumentException"), true)
    }

    @TestCase
    func judgmentFamilyConsistentForSpaceName(): Unit {
        let dir = newScratch("space")
        Directory.create("${dir}/sub")
        let p = "${dir}/sub "
        let e = exists(p)
        let fi = probeUnit { => FileInfo(p).size }
        let _ = remove(dir, recursive: true)
        @Expect(e, true)
        @Expect(fi, "NO-THROW")
    }

    @TestCase
    func walkReadFromOrderConsistent(): Unit {
        let dir = newScratch("order")
        Directory.create("${dir}/sub")
        File.writeTo("${dir}/b.txt", [1])
        File.writeTo("${dir}/a.txt", [2])
        File.writeTo("${dir}/sub/z.txt", [3])
        let collector = NameCollector()
        Directory.walk(Path(dir), { fi: FileInfo => collector.names.add(fi.name); true })
        let rfNames = ArrayList<String>()
        for (e in Directory.readFrom(dir)) { rfNames.add(e.name) }
        var same = collector.names.size == rfNames.size
        if (same) {
            for (i in 0..rfNames.size) {
                if (collector.names[i] != rfNames[i]) { same = false }
            }
        }
        let _ = remove(dir, recursive: true)
        @Expect(same, true)
    }

    @TestCase
    func selfReferenceRefused(): Unit {
        let dir = newScratch("self")
        File.writeTo("${dir}/f.txt", [1, 2, 3])
        let r1 = probeUnit { => rename("${dir}/f.txt", to: "${dir}/f.txt") }
        let r2 = probeUnit { => rename("${dir}/f.txt", to: "${dir}/f.txt", overwrite: true) }
        let r3 = probeUnit { => copy("${dir}/f.txt", to: "${dir}/f.txt") }
        let r4 = probeUnit { => copy("${dir}/f.txt", to: "${dir}/f.txt", overwrite: true) }
        let intact = try { File.readFrom("${dir}/f.txt") == [1, 2, 3] } catch (e: Exception) { false }
        let _ = remove(dir, recursive: true)
        @Expect(r1.contains("FSException"), true)
        @Expect(r2.contains("FSException"), true)
        @Expect(r3.contains("FSException"), true)
        @Expect(r4.contains("FSException"), true)
        @Expect(intact, true)
    }

    @TestCase
    func dirAttributeSettersNoop(): Unit {
        let dir = newScratch("dirattr")
        Directory.create("${dir}/d")
        let info = FileInfo("${dir}/d")
        let w = info.setWritable(false)
        let w2 = info.setWritable(true)
        let x = info.setExecutable(true)
        let _ = remove(dir, recursive: true)
        @Expect(w, false)
        @Expect(w2, false)
        @Expect(x, false)
    }

    @TestCase
    func caseCollisionTruncatesSameFile(): Unit {
        let dir = newScratch("cc")
        Directory.create("${dir}/cc")
        File.writeTo("${dir}/cc/A.txt", [65])
        let r = probeUnit { => File.writeTo("${dir}/cc/a.txt", [66]) }
        var entries = 0
        for (e in Directory.readFrom("${dir}/cc")) { entries += 1 }
        let sz = try { File.readFrom("${dir}/cc/A.txt").size } catch (e: Exception) { -1 }
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(entries, 1)
        @Expect(sz, 1)
    }

    @TestCase
    func devicePathBehaviorPins(): Unit {
        let dir = newScratch("dev")
        Directory.create("${dir}/d1")
        File.writeTo("${dir}/d1/f.txt", [1])
        let dev = "\\\\?\\${canonicalize(dir).toString()}"
        let ex = exists("${dev}\\d1\\f.txt")
        let can = probeUnit { => canonicalize("${dev}\\d1\\f.txt").toString() }
        let folded = Path("${dev}\\d1\\..\\f.txt").normalize().toString()
        let canDot = probeUnit { => canonicalize("${dev}\\d1\\..\\d1\\f.txt").toString() }
        let _ = remove(dir, recursive: true)
        @Expect(ex, true)
        @Expect(can.contains("NO-THROW"), true)
        @Expect(folded.contains(".."), false)
        @Expect(canDot.contains("FSException"), true)
    }

    @TestCase
    func devicePathCopyRenameBothSupported(): Unit {
        let dir = newScratch("devcr")
        Directory.create("${dir}/d1")
        File.writeTo("${dir}/a.txt", [1])
        File.writeTo("${dir}/b.txt", [1])
        let dev = "\\\\?\\${canonicalize(dir).toString()}"
        let renameOk = probeUnit { => rename("${dir}/a.txt", to: "${dev}\\a2.txt") }.startsWith("NO-THROW")
        let copyOk = probeUnit { => copy("${dir}/b.txt", to: "${dev}\\b2.txt") }.startsWith("NO-THROW")
        let _ = remove(dir, recursive: true)
        @Expect(renameOk, true)
        @Expect(copyOk, true)
    }

    @TestCase
    func invalidCharJudgmentFamilyConsistent(): Unit {
        let dir = newScratch("badchar")
        let bads = ["a|b", "a<b", "a>b", "a\"b", "a*b", "a?b", "a\u{0001}b"]
        var consistent = true
        for (n in bads) {
            let full = "${dir}/${n}"
            let ex = exists(full)
            let cr = probeUnit { => File.create(full) }
            let after = exists(full)
            let cn = probeUnit { => canonicalize(full) }
            let dc = probeUnit { => Directory.create(full) }
            if (!(ex == false && cr.contains("FSException") && after == false
                  && cn.contains("FSException") && dc.contains("FSException"))) {
                consistent = false
            }
        }
        let _ = remove(dir, recursive: true)
        @Expect(consistent, true)
    }

    @TestCase
    func missingDriveJudgmentFamilyConsistent(): Unit {
        var dqScan = ""
        for (l in ["E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z"]) {
            if (!exists("${l}:\\")) { dqScan = l; break }
        }
        let dq = dqScan
        if (dq == "") { return }
        let e1 = exists("${dq}:\\")
        let e2 = exists("${dq}:\\nope.txt")
        let fi = probeUnit { => FileInfo("${dq}:\\").size }
        let cr = probeUnit { => Directory.create("${dq}:\\hlt_nd_dir") }
        let afterCr = exists("${dq}:\\hlt_nd_dir")
        let wr = probeUnit { => File.writeTo("${dq}:\\hlt_blackhole.txt", [1]) }
        let afterWr = exists("${dq}:\\hlt_blackhole.txt")
        @Expect(e1, false)
        @Expect(e2, false)
        @Expect(fi.contains("FSException"), true)
        @Expect(cr.contains("FSException"), true)
        @Expect(afterCr, false)
        @Expect(wr.contains("FSException"), true)
        @Expect(afterWr, false)
    }

    @TestCase
    func readFromFilePathThrows(): Unit {
        let dir = newScratch("rdfile")
        File.writeTo("${dir}/f.txt", [1, 2])
        let r = probeUnit { => Directory.readFrom("${dir}/f.txt") }
        let intact = try { File.readFrom("${dir}/f.txt") == [1, 2] } catch (e: Exception) { false }
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(intact, true)
    }

    @TestCase
    func componentLimitViaDevicePathPins(): Unit {
        let dir = "./hlt_cov_scratch_comp"
        let _ = probeUnit { => removeIfExists(dir, recursive: true) }
        if (exists(dir)) {
            let prev = canonicalize(dir).toString()
            let _ = probeUnit { => let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", prev],
                workingDirectory: None<Path>, environment: None<Map<String, String>>,
                stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
        }
        Directory.create(dir, recursive: true)
        Directory.create("${dir}/a1", recursive: true)
        let dev = "\\\\?\\" + canonicalize("${dir}/a1").toString()
        var n255m = ""
        for (i in 0..251) { n255m += "L" }
        let n255 = n255m + ".txt"
        let r255 = probeUnit { => File.create("${dev}\\${n255}") }
        let ok255 = try { exists("${dev}\\${n255}") } catch (e: Exception) { false }
        var n256m = ""
        for (i in 0..252) { n256m += "L" }
        let n256 = n256m + ".txt"
        let r256 = probeUnit { => File.create("${dev}\\${n256}") }
        var res256 = false
        try { res256 = exists("${dev}\\${n256}") } catch (e: Exception) { res256 = false }
        let shortOk = probeUnit { => File.create("${dev}\\short.txt") }
        let _ = probeUnit { => remove(dir, recursive: true) }
        if (exists(dir)) {
            let abs = canonicalize(dir).toString()
            let _ = probeUnit { => let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", abs],
                workingDirectory: None<Path>, environment: None<Map<String, String>>,
                stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
        }
        @Expect(r255, "NO-THROW")
        @Expect(ok255, true)
        @Expect(r256.contains("FSException"), true)
        @Expect(res256, false)
        @Expect(shortOk, "NO-THROW")
    }

    @TestCase
    func hardlinkStandardRefusalsNoResidue(): Unit {
        let dir = newScratch("hlref")
        let target = "${dir}/t.txt"
        File.writeTo(target, [1])
        var dRoot = ""
        for (c in ["D:\\", "E:\\", "F:\\"]) {
            let p = "${c}cj_hlt_probe"
            if (probeUnit { => Directory.create(p) } == "NO-THROW") { dRoot = p; break }
        }
        if (dRoot != "") {
            let d = dRoot
            let dst = "${d}\\hlt_lnk.txt"
            let r1 = probeUnit { => HardLink.create(dst, to: target) }
            var res1 = false
            try { res1 = exists(dst) } catch (e: Exception) { res1 = false }
            let tgtIntact = try { File.readFrom(target) == [1] } catch (e: Exception) { false }
            let _ = probeUnit { => remove(d, recursive: true) }
            @Expect(r1.contains("FSException"), true)
            @Expect(res1, false)
            @Expect(tgtIntact, true)
        }
        Directory.create("${dir}/d1", recursive: true)
        let r2 = probeUnit { => HardLink.create("${dir}/lnk_dir", to: "${dir}/d1") }
        var res2 = false
        try { res2 = exists("${dir}/lnk_dir") } catch (e: Exception) { res2 = false }
        let dirIntact = exists("${dir}/d1")
        let _ = remove(dir, recursive: true)
        @Expect(r2.contains("FSException"), true)
        @Expect(res2, false)
        @Expect(dirIntact, true)
    }

    @TestCase
    func parentIsFileAllChannelsRefused(): Unit {
        let dir = newScratch("pfile")
        let cf = "${dir}/c_file.txt"
        File.writeTo(cf, [1])
        File.writeTo("${dir}/c_src.txt", [2])
        let c1 = probeUnit { => File.create("${cf}/child.txt") }
        let c2 = probeUnit { => Directory.create("${cf}/sub") }
        let c3 = probeUnit { => copy("${dir}/c_src.txt", to: "${cf}/x.txt", overwrite: true) }
        let c4 = probeUnit { => File.appendTo("${cf}/y.txt", [1]) }
        let cIntact = try { File.readFrom(cf) == [1] } catch (e: Exception) { false }
        var res2 = false
        try { res2 = exists("${cf}/sub") } catch (e: Exception) { res2 = false }
        let _ = remove(dir, recursive: true)
        @Expect(c1.contains("FSException"), true)
        @Expect(c2.contains("FSException"), true)
        @Expect(c3.contains("FSException"), true)
        @Expect(c4.contains("FSException"), true)
        @Expect(res2, false)
        @Expect(cIntact, true)
    }

    @TestCase
    func yearExtremesInstantSemantics(): Unit {
        let dir = newScratch("yeartest")
        let cases: Array<(String, String, Int64)> = [
            ("y2100", "2100-06-15T12:00:00", 2100),
            ("y3000mid", "3000-01-01T00:00:00", 2999),
            ("y1980mid", "1980-01-01T00:00:00", 1979),
        ]
        var allExact = true
        for (cv in cases) {
            let fp = "${dir}/${cv[0]}.txt"
            File.writeTo(fp, [1])
            let t = probeUnit { => let _ = executeWithOutput("powershell", ["-NoProfile", "-Command",
                "[IO.File]::SetLastWriteTime('" + fp + "', [DateTime]'2026-01-01')"],
                workingDirectory: None<Path>, environment: None<Map<String, String>>,
                stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
            let _ = t
            let setOk = probeUnit { => let _ = executeWithOutput("powershell", ["-NoProfile", "-Command",
                "$d=[DateTime]::Parse('" + cv[1] + "'); [IO.File]::SetLastWriteTime('" + fp + "', $d)"],
                workingDirectory: None<Path>, environment: None<Map<String, String>>,
                stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
            let year = try { FileInfo(fp).lastModificationTime.year } catch (e: Exception) { -1 }
            if (setOk != "NO-THROW" || year != cv[2]) { allExact = false }
        }
        let fp1601 = "${dir}/y1601.txt"
        File.writeTo(fp1601, [1])
        let before = FileInfo(fp1601).lastModificationTime
        let _ = probeUnit { => let _ = executeWithOutput("powershell", ["-NoProfile", "-Command",
            "$d=[DateTime]::Parse('1601-01-01T00:00:00'); [IO.File]::SetLastWriteTime('" + fp1601 + "', $d)"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
        let after1601 = try { FileInfo(fp1601).lastModificationTime.year } catch (e: Exception) { -1 }
        let _ = remove(dir, recursive: true)
        @Expect(allExact, true)
        @Expect(after1601, 2026)
    }

    @TestCase
    func leafTrailingSuffixCreateLandsClean(): Unit {
        let base = "./hlt_cov_leaf"
        let _ = removeIfExists(base, recursive: true)
        Directory.create(base, recursive: true)
        let forms = ["f.", "f ", "f. ", "f .", "f.."]
        var allOk = true
        for (i in 0..forms.size) {
            let sub = "${base}/b${i}"
            Directory.create(sub, recursive: true)
            let cr = probeUnit { => File.create("${sub}/${forms[i]}") }
            File.writeTo("${sub}/${forms[i]}", [7])
            var landed = false
            for (e in Directory.readFrom(sub)) { if (e.name == "f") { landed = true } }
            let count = Directory.readFrom(sub).size
            let dataOk = try { File.readFrom("${sub}/f") == [7] } catch (e: Exception) { false }
            if (!(cr == "NO-THROW" && landed && count == 1 && dataOk)) { allOk = false }
        }
        Directory.create("${base}/dots", recursive: true)
        let rd = probeUnit { => File.create("${base}/dots/...") }
        let dotsCount = Directory.readFrom("${base}/dots").size
        Directory.create("${base}/legal", recursive: true)
        let r1 = probeUnit { => File.create("${base}/legal/.f") }
        let r2 = probeUnit { => File.create("${base}/legal/a..b") }
        let l1 = try { exists("${base}/legal/.f") } catch (e: Exception) { false }
        let l2 = try { exists("${base}/legal/a..b") } catch (e: Exception) { false }
        let _ = removeIfExists(base, recursive: true)
        @Expect(allOk, true)
        @Expect(rd.contains("FSException") || dotsCount == 0, true)
        @Expect(r1, "NO-THROW")
        @Expect(r2, "NO-THROW")
        @Expect(l1, true)
        @Expect(l2, true)
    }

    @TestCase
    func hardlinkCaseCollisionRefused(): Unit {
        let base = "./hlt_cov_hlcase"
        let _ = removeIfExists(base, recursive: true)
        Directory.create(base, recursive: true)
        File.writeTo("${base}/a.txt", [1, 2, 3])
        let d1 = probeUnit { => HardLink.create("${base}/B.txt", to: "${base}/a.txt") }
        let d1shared = try { File.readFrom("${base}/B.txt") == [1, 2, 3] } catch (e: Exception) { false }
        let d1count = Directory.readFrom(base).size
        let d2 = probeUnit { => HardLink.create("${base}/A.txt", to: "${base}/a.txt") }
        let d2count = Directory.readFrom(base).size
        let d2intact = try { File.readFrom("${base}/a.txt") == [1, 2, 3] } catch (e: Exception) { false }
        let _ = removeIfExists(base, recursive: true)
        @Expect(d1, "NO-THROW")
        @Expect(d1shared, true)
        @Expect(d1count, 2)
        @Expect(d2.contains("FSException"), true)
        @Expect(d2count, 2)
        @Expect(d2intact, true)
    }

    @TestCase
    func createMiddleDotSpaceNativeDivergence(): Unit {
        let base = "./hlt_cov_middots"
        let _ = removeIfExists(base, recursive: true)
        Directory.create("${base}/c1", recursive: true)
        let mk = probeUnit { => Directory.create("${base}/c1/d1. ") }
        var landedName = ""
        for (e in Directory.readFrom("${base}/c1")) { landedName = e.name }
        let cr = probeUnit { => File.create("${base}/c1/d1. /g.txt") }
        let crLanded = try { exists("${base}/c1/d1/g.txt") } catch (e: Exception) { false }
        let fi = probeUnit { => let _ = FileInfo("${base}/c1/d1. ").size }
        let _ = removeIfExists(base, recursive: true)
        @Expect(mk, "NO-THROW")
        @Expect(landedName, "d1")
        @Expect(cr, "NO-THROW")
        @Expect(crLanded, true)
        @Expect(fi, "NO-THROW")
    }
}
