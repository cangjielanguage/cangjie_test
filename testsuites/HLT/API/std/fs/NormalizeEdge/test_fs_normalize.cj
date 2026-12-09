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

func swapSepT(s: String): String {
    let arr = ArrayList<UInt8>()
    for (ch in s) {
        if (ch == 92) { arr.add(47) } else if (ch == 47) { arr.add(92) } else { arr.add(ch) }
    }
    return String.fromUtf8(arr.toArray())
}

func normIs(input: String, want: String): Bool {
    let g = Path(input).normalize().toString()
    return g == want || g == swapSepT(want)
}

@Test
class TestFsNormalize {
    @TestCase
    func normalizeCoreVectors(): Unit {
        @Expect(normIs("a/b/.", "a/b"), true)
        @Expect(normIs("a/b/./.", "a/b"), true)
        @Expect(normIs("a/..", "."), true)
        @Expect(normIs("a/b/..", "a"), true)
        @Expect(normIs("a/b/../..", "."), true)
        @Expect(normIs("./abc", "abc"), true)
        @Expect(normIs("./", "."), true)
        @Expect(normIs("../abc", "../abc"), true)
        @Expect(normIs("/a/..", "/"), true)
        @Expect(normIs("/..", "/"), true)
        @Expect(normIs("a//b", "a/b"), true)
        @Expect(normIs("c:a/..", "c:"), true)
        @Expect(normIs("c:\\..", "c:\\"), true)
    }

    @TestCase
    func normalizeUncPreserved(): Unit {
        @Expect(normIs("//a/b", "//a/b"), true)
        @Expect(normIs("\\\\a\\b\\c", "\\\\a\\b\\c"), true)
    }

    @TestCase
    func normalizeIdempotentSpecialForms(): Unit {
        let forms = [" ", "  ", " .", ". ", " . ", "a .", "a. ",
            "\\\\server", "///server/share", "\\\\?\\"]
        var idem = true
        var probed = 0
        for (s in forms) {
            let n1 = try { Path(s).normalize().toString() } catch (e: Exception) { "THROW" }
            if (n1 == "THROW") { continue }
            probed += 1
            let n2 = try { Path(n1).normalize().toString() } catch (e: Exception) { "THROW2" }
            if (n2 != n1) { idem = false }
        }
        @Expect(probed >= 8, true)
        @Expect(idem, true)
    }

    @TestCase
    func ntpathNormParityPinned(): Unit {
        @Expect(normIs("", "."), true)
        @Expect(normIs("/", "\\"), true)
        @Expect(normIs("//", "\\\\"), true)
        @Expect(normIs("///", "\\\\\\"), true)
        @Expect(normIs("///a/b", "\\\\\\a\\b"), true)
        @Expect(normIs("//a", "\\\\a"), true)
        @Expect(normIs("//a/", "\\\\a\\"), true)
        @Expect(normIs("//a/b", "\\\\a\\b"), true)
        @Expect(normIs("//a/b/..", "\\\\a\\b\\"), true)
        @Expect(normIs("//a/b/../..", "\\\\a\\b\\"), true)
        @Expect(normIs("//a/..", "\\\\a\\.."), true)
        @Expect(normIs("\\\\a\\b\\..", "\\\\a\\b\\"), true)
        @Expect(normIs("\\\\\\\\a\\b\\..", "\\\\\\\\a"), true)
        @Expect(normIs("c:a/..", "c:"), true)
        @Expect(normIs("c:\\a\\..", "c:\\"), true)
        @Expect(normIs("c:a\\..\\..", "c:.."), true)
        @Expect(normIs("c:/../a", "c:\\a"), true)
        @Expect(normIs("a/b/../..", "."), true)
        @Expect(normIs("a/./", "a"), true)
        @Expect(normIs("a/../", "."), true)
        @Expect(normIs(".//a", "a"), true)
        @Expect(normIs("x/../x", "x"), true)
        @Expect(normIs("a/b\\c", "a\\b\\c"), true)
    }

    @TestCase
    func isabsCorpusPinned(): Unit {
        @Expect(Path("a").isAbsolute(), false)
        @Expect(Path("a/b").isAbsolute(), false)
        @Expect(Path("/").isAbsolute(), true)
        @Expect(Path("//").isAbsolute(), true)
        @Expect(Path("\\").isAbsolute(), true)
        @Expect(Path("/a").isAbsolute(), true)
        @Expect(Path("\\a").isAbsolute(), true)
        @Expect(Path("//a").isAbsolute(), true)
        @Expect(Path("c:").isAbsolute(), false)
        @Expect(Path("c:a").isAbsolute(), false)
        @Expect(Path("c:/a").isAbsolute(), true)
        @Expect(Path("c:\\a").isAbsolute(), true)
        @Expect(Path("\\\\a\\b").isAbsolute(), true)
        @Expect(Path("c:\\").isAbsolute(), true)
        @Expect(Path("/a/b/../c").isAbsolute(), true)
    }

    @TestCase
    func normalizeEmptyDotParity(): Unit {
        @Expect(normIs("", "."), true)
    }

    @TestCase
    func normalizeUncDotFoldToShareRoot(): Unit {
        @Expect(normIs("//a/b/..", "//a"), true)
        @Expect(normIs("//a/b/../..", "//a"), true)
    }

    @TestCase
    func normalizeUncNoTrailingSepAfterFold(): Unit {
        let g = Path("//a/b/..").normalize().toString()
        @Expect(g.endsWith("\\"), false)
        @Expect(g.endsWith("/"), false)
    }

    @TestCase
    func normalizeIdempotentWithColonComponent(): Unit {
        let n1 = Path("/..\\..\\:ads\\x").normalize().toString()
        let n2 = Path(n1).normalize().toString()
        @Expect(n1, n2)
    }

    @TestCase
    func canonicalizeTrueCasing(): Unit {
        let dir = "./hlt_norm_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create("${dir}/CaseTest", recursive: true)
        let got = canonicalize("${dir}/casetest").toString()
        let _ = remove(dir, recursive: true)
        @Expect(got.endsWith("CaseTest"), true)
    }

    @TestCase
    func canonicalizeLazyMidCancel(): Unit {
        let dir = "./hlt_norm_scratch2"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create("${dir}/d1/d2", recursive: true)
        let got = canonicalize("${dir}/nope_x/../d1/d2").toString()
        let want = canonicalize("${dir}/d1/d2").toString()
        let _ = remove(dir, recursive: true)
        @Expect(got, want)
    }

    @TestCase
    func canonicalizeMissingThrows(): Unit {
        @Expect(probeUnit { => let _ = canonicalize("./no_such_path_xyz") }.contains("FSException"), true)
    }

    @TestCase
    func canonicalizeBackslashAbsoluteOutput(): Unit {
        let dir = "./hlt_norm_scratch3"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let got = canonicalize(dir).toString()
        let _ = remove(dir, recursive: true)
        @Expect(got.contains("\\"), true)
        @Expect(got.contains("/"), false)
    }

    @TestCase
    func canonicalizeIdempotentAndCwd(): Unit {
        let dir = "./hlt_norm_scratch4"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let c1 = canonicalize(dir).toString()
        let c2 = canonicalize(c1).toString()
        let cwd = canonicalize(".").toString()
        let _ = remove(dir, recursive: true)
        @Expect(c1, c2)
        @Expect(cwd.size > 0, true)
    }
}

func probeUnit(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}
