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
import std.process.*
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

@Test
class TestFsPathCore {
    @TestCase
    func splitDocExamples(): Unit {
        @Expect(Path("./NewFile.txt").fileName, "NewFile.txt")
        @Expect(Path("./a.b.c").extensionName, "c")
        @Expect(Path("./a.b.c").fileNameWithoutExtension, "a.b")
        @Expect(Path("./.gitignore").extensionName, "gitignore")
        @Expect(Path("./NewDir/").fileName, "NewDir")
        @Expect(Path("/a/b/c").parent.toString(), "/a/b")
        @Expect(Path("/").parent.toString(), "/")
        @Expect(Path("/a/./../b").parent.toString(), "/a/./..")
    }

    @TestCase
    func parentKeepsRootSep(): Unit {
        @Expect(Path("c:\\a.txt").parent.toString(), "c:\\")
        @Expect(Path("c:").parent.toString(), "c:")
        @Expect(Path("\\\\Server\\Share\\a.txt").parent.toString(), "\\\\Server\\Share\\")
        @Expect(Path("\\\\?\\UNC\\Server\\Share\\xx\\yy").parent.toString(), "\\\\?\\UNC\\Server\\Share\\xx")
    }

    @TestCase
    func eqSeparatorForms(): Unit {
        @Expect(Path("a/b") == Path("a/b/"), true)
        @Expect(Path("a/b") == Path("c/d"), false)
    }

    @TestCase
    func eqCaseNotFoldedPinned(): Unit {
        @Expect(Path("a/b") == Path("A/B"), false)
        @Expect(Path("c:\\a.txt") == Path("C:\\A.TXT"), false)
    }

    @TestCase
    func overLongPathExistsSilentFalse(): Unit {
        var longName = ""
        for (i in 0..5000) { longName += "l" }
        @Expect(exists("./no_such_dir/${longName}.txt"), false)
    }

    @TestCase
    func oddFormParsePins(): Unit {
        @Expect(Path("a//b").fileName, "b")
        @Expect(Path("a//b").parent.toString(), "a")
        @Expect(Path("a/.").parent.toString(), "a")
        @Expect(Path("a/..").parent.toString(), "a")
        @Expect(Path("C:file.txt").parent.toString(), "C:")
        @Expect(Path("C:file.txt").fileName, "file.txt")
        @Expect(Path("a.").extensionName, "")
        @Expect(Path("a.").fileName, "a.")
        @Expect(Path("..").fileName, "..")
        @Expect(Path("..").fileNameWithoutExtension, ".")
        @Expect(probeUnit { => let _ = Path("").fileName }.contains("IllegalArgumentException"), true)
        @Expect(probeUnit { => let _ = Path("").extensionName }.contains("IllegalArgumentException"), true)
    }

    @TestCase
    func adsExtensionNameColonPin(): Unit {
        @Expect(Path("ads.txt:secret").extensionName, "txt:secret")
        @Expect(Path("ads.txt:secret").fileName, "ads.txt:secret")
    }

    @TestCase
    func hashCodeContractWithFoldedEquality(): Unit {
        @Expect(Path("a/b").hashCode() == Path("a/b/").hashCode(), true)
        @Expect(Path("a/b").hashCode() == Path("A/B").hashCode(), false)
    }

    @TestCase
    func isAbsoluteWindowsForms(): Unit {
        @Expect(Path("c:\\a").isAbsolute(), true)
        @Expect(Path("/a").isAbsolute(), true)
        @Expect(Path("\\\\srv\\share").isAbsolute(), true)
        @Expect(Path("c:a").isAbsolute(), false)
        @Expect(Path("./a").isAbsolute(), false)
        @Expect(Path("c:a").isRelative(), true)
    }

    @TestCase
    func longPathWin32CliffPins(): Unit {
        let base = "./hlt_lp_scratch"
        let _ = removeIfExists(base, recursive: true)
        Directory.create(base, recursive: true)
        let prefix = canonicalize(base).toString() + "\\"
        var okName = ""
        for (i in 0..(259 - prefix.size - 4)) { okName += "L" }
        okName += ".txt"
        let okPath = "${prefix}${okName}"
        let okCreated = probeUnit { => File.writeTo(okPath, [65]) } == "NO-THROW"
        let okGone = probeUnit { => remove(okPath) } == "NO-THROW"
        var badName = ""
        for (i in 0..(260 - prefix.size - 4)) { badName += "L" }
        badName += ".txt"
        let badPath = "${prefix}${badName}"
        let badThrown = probeUnit { => File.writeTo(badPath, [65]) }.contains("FSException")
        let _ = remove(base, recursive: true)
        @Expect(okCreated, true)
        @Expect(okGone, true)
        @Expect(badThrown, true)
    }

    @TestCase
    func deepTreeCreateUnderSystemLimit(): Unit {
        let base = "./hlt_deep104"
        var allOk = true
        for (round in 1..3) {
            let _ = probeUnit { => let absBase = canonicalize(base).toString()
                let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", absBase],
                    workingDirectory: None<Path>, environment: None<Map<String, String>>,
                    stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
            Directory.create(base, recursive: true)
            var relBuild = base
            for (i in 0..104) { relBuild += "/a" }
            let rel = relBuild
            let r = probeUnit { => Directory.create(rel, recursive: true) }
            let leaf = probeUnit { => File.writeTo("${rel}/leaf.txt", [65]) }
            let leafAlive = exists("${rel}/leaf.txt")
            if (!(r.contains("NO") && leaf.contains("NO") && leafAlive)) { allOk = false }
            let _ = probeUnit { => let absBase = canonicalize(base).toString()
                let _ = executeWithOutput("cmd", ["/c", "rmdir", "/s", "/q", absBase],
                    workingDirectory: None<Path>, environment: None<Map<String, String>>,
                    stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
        }
        @Expect(allOk, true)
    }

    @TestCase
    func extLeadingDotSemanticsPinned(): Unit {
        @Expect(Path(".cshrc").extensionName, "cshrc")
        @Expect(Path(".cshrc").fileNameWithoutExtension, "")
        @Expect(Path(".cshrc").fileName, ".cshrc")
        @Expect(Path(".txt").extensionName, "txt")
        @Expect(Path("a.txt").extensionName, "txt")
        @Expect(Path("a.b.txt").extensionName, "txt")
        @Expect(Path("dir.tar.bz2").extensionName, "bz2")
    }

    @TestCase
    func trailingSepParseLandsLastComp(): Unit {
        @Expect(Path("a/").parent.toString(), "")
        @Expect(Path("a/").fileName, "a")
        @Expect(Path("a\\").parent.toString(), "")
        @Expect(Path("a\\").fileName, "a")
    }
    @TestCase
    func uncParentSemanticsPinned(): Unit {
        @Expect(Path("//a/b").parent.toString(), "//a/b")
        @Expect(Path("//a").fileName, "")
        @Expect(Path("///").parent.toString(), "///")
        @Expect(Path("/a").parent.toString(), "/")
        @Expect(Path("a").parent.toString(), "")
    }
    @TestCase
    func parentChainUncReflexiveNonTerminating(): Unit {
        let p0 = Path("//a/b")
        var p = p0
        var moved = false
        for (i in 0..3) {
            let nxt = p.parent
            if (nxt.toString() != p.toString()) { moved = true }
            p = nxt
        }
        @Expect(moved, true)
        @Expect(p.toString() != p0.toString(), true)
    }

    @TestCase
    func relativeChainPoisonViaEmpty(): Unit {
        var p = Path("a/b")
        var clean = true
        for (i in 0..3) {
            try { p = p.parent } catch (e: Exception) { clean = false; break }
        }
        @Expect(clean, true)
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
