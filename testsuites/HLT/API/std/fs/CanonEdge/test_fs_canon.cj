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

func probeStr(body: () -> String): String {
    try {
        return "OK ${body()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

@Test
class TestFsCanon {
    @TestCase
    func driveFormPins(): Unit {
        let cwd = canonicalize(".").toString()
        let b1 = probeStr { => canonicalize("C:\\").toString() }
        let b2 = probeStr { => canonicalize("C:").toString() }
        let b3 = probeStr { => canonicalize("c:/").toString() }
        @Expect(b1, "OK C:\\")
        @Expect(b2, "OK ${cwd}")
        @Expect(b3.startsWith("OK "), true)
        @Expect(b3.size <= 6, true)
    }

    @TestCase
    func driveRelativeExistingTarget(): Unit {
        let cwd = canonicalize(".").toString()
        Directory.create("./hlt_canon_build", recursive: true)
        let f1 = probeStr { => canonicalize("C:hlt_canon_build").toString() }
        let _ = removeIfExists("./hlt_canon_build", recursive: true)
        @Expect(f1, "OK ${cwd}\\hlt_canon_build")
    }

    @TestCase
    func devicePathBadFormsRefused(): Unit {
        let a5 = probeStr { => canonicalize("\\\\?").toString() }
        let a6 = probeStr { => canonicalize("\\\\?\\UNC").toString() }
        let a7 = probeStr { => canonicalize("\\\\?\\UNC\\").toString() }
        @Expect(a5.contains("THROW"), true)
        @Expect(a6.contains("THROW"), true)
        @Expect(a7.contains("THROW"), true)
    }

    @TestCase
    func devicePathPrefixCanonicalizePins(): Unit {
        let q1 = probeStr { => canonicalize("\\\\?\\C:\\Windows").toString() }
        let q3 = probeStr { => canonicalize("\\\\?\\UNC\\localhost\\C$\\Windows").toString() }
        @Expect(q1, "OK \\\\?\\C:\\Windows")
        @Expect(q3, "OK \\\\?\\UNC\\localhost\\C$\\Windows")
    }

    @TestCase
    func trailingStripSemanticsPins(): Unit {
        let dir = "./hlt_canon_strip"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create("${dir}/d1x", recursive: true)
        File.writeTo("${dir}/d1x/g.txt", [1])
        let abs = canonicalize(dir).toString()
        let d1 = probeStr { => canonicalize("${abs}/d1x ").toString() }
        let d2 = probeStr { => canonicalize("${abs}/d1x.").toString() }
        let d4 = probeStr { => canonicalize("${abs}\\d1x.\\g.txt").toString() }
        let q4 = probeStr { => canonicalize("${abs}\\d1x \\g.txt").toString() }
        let _ = removeIfExists(dir, recursive: true)
        @Expect(d1.contains("d1x"), true)
        @Expect(d1.endsWith("d1x"), true)
        @Expect(d2.endsWith("d1x"), true)
        @Expect(d4.contains("THROW"), false)
        @Expect(q4.contains("THROW"), true)
    }

    @TestCase
    func missingPathThrowsPin(): Unit {
        let r = probeStr { => canonicalize("C:\\hlt_nonexist_xyz\\f.txt").toString() }
        @Expect(r.contains("THROW"), true)
    }

    @TestCase
    func canonicalizeAdsStreamVerbatim(): Unit {
        let base = "./hlt_canon_ads"
        let _ = removeIfExists(base, recursive: true)
        Directory.create("${base}/inner", recursive: true)
        File.writeTo("${base}/inner/ads.txt", [1])
        File.writeTo("${base}/inner/ads.txt:secret", [83])
        let abs = canonicalize("${base}/inner").toString()
        let r = probeStr { => canonicalize("${abs}/ads.txt:secret").toString() }
        let _ = removeIfExists(base, recursive: true)
        @Expect(r, "OK ${abs}\\ads.txt:secret")
    }

    @TestCase
    func canonicalizePlainUncOutputWellFormed(): Unit {
        let u = probeStr { => canonicalize("\\\\localhost\\C$\\Windows").toString() }
        @Expect(u.startsWith("OK \\\\"), true)
        let out = try { canonicalize("\\\\localhost\\C$\\Windows").toString() } catch (e: Exception) { "" }
        let refeed = probeUnit { => exists(out) }
        @Expect(refeed, "NO-THROW")
        @Expect(exists(out), true)
    }

    @TestCase
    func deviceNameJudgmentFamilyConsistent(): Unit {
        let w = probeUnit { => File.writeTo("NUL", [1, 2, 3]) }
        let ex = exists("NUL")
        let fi = probeUnit { => let _ = FileInfo("NUL").size }
        let ca = probeUnit { => canonicalize("NUL") }
        let writeAccepted = w.contains("NO-THROW")
        let judgmentAccepts = ex && !fi.contains("THROW") && !ca.contains("THROW")
        let consistent = (writeAccepted && judgmentAccepts) || !writeAccepted
        @Expect(consistent, true)
    }

    @TestCase
    func suffixedDeviceRegularFilesPinned(): Unit {
        let base = "./hlt_canon_sfx"
        let _ = removeIfExists(base, recursive: true)
        Directory.create(base, recursive: true)
        let names = ["NUL.txt", "CON.txt", "AUX.txt", "PRN.txt", "COM1.txt", "LPT1.txt"]
        var blackHoles = 0
        var landed = 0
        for (n in names) {
            let r = probeUnit { => File.create("${base}/${n}") }
            var found = false
            for (e in Directory.readFrom(base)) { if (e.name == n) { found = true } }
            if (r == "NO-THROW" && found) { landed += 1 }
            if (r == "NO-THROW" && !found) { blackHoles += 1 }
        }
        let cv = probeUnit { => File.create("${base}/nul.txt") }
        let _ = removeIfExists(base, recursive: true)
        @Expect(blackHoles, 0)
        @Expect(landed, names.size)
        @Expect(cv.contains("FSException"), true)
    }

    @TestCase
    func subdirDeviceNativeAsymmetry(): Unit {
        let base = "./hlt_canon_subdev"
        let _ = removeIfExists(base, recursive: true)
        Directory.create("${base}/s1", recursive: true)
        let wNul = probeUnit { => File.writeTo("${base}/s1/NUL", [1]) }
        var nulEntry = false
        for (e in Directory.readFrom("${base}/s1")) { if (e.name == "NUL") { nulEntry = true } }
        Directory.create("${base}/s2", recursive: true)
        let wCon = probeUnit { => File.writeTo("${base}/s2/CON", [1]) }
        let conEx = try { exists("${base}/s2/CON") } catch (e: Exception) { false }
        let _ = removeIfExists(base, recursive: true)
        @Expect(wNul, "NO-THROW")
        @Expect(nulEntry, false)
        @Expect(wCon, "NO-THROW")
        @Expect(conEx, true)
    }
}
