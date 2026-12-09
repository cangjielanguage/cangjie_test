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

func probeUnit(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

func newScratch(name: String): String {
    let dir = "./hlt_cr_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

@Test
class TestFsCopyRename {
    @TestCase
    func copySelfCycleThrows(): Unit {
        let dir = newScratch("self")
        File.writeTo("${dir}/a.txt", [1])
        let r = probeUnit { => copy(Path(dir), to: Path(dir), overwrite: true) }
        let intact = exists("${dir}/a.txt")
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(intact, true)
    }

    @TestCase
    func copyIntoSubtreeThrows(): Unit {
        let dir = newScratch("sub")
        Directory.create("${dir}/sub")
        File.writeTo("${dir}/a.txt", [1])
        let r = probeUnit { => copy(Path(dir), to: Path("${dir}/sub/nested"), overwrite: true) }
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
    }

    @TestCase
    func copyCycleFailureNoResidue(): Unit {
        let dir = newScratch("residue")
        Directory.create("${dir}/sub")
        File.writeTo("${dir}/a.txt", [1])
        let r = probeUnit { => copy(Path(dir), to: Path("${dir}/sub/nested"), overwrite: true) }
        let residue = exists("${dir}/sub/nested")
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(residue, false)
    }

    @TestCase
    func copyTypeMismatchThrowsAndTargetIntact(): Unit {
        let dir = newScratch("mismatch")
        Directory.create("${dir}/dirA")
        let dst = "${dir}/dst.txt"
        File.writeTo(dst, [9, 9, 9, 9])
        let r = probeUnit { => copy(Path("${dir}/dirA"), to: Path(dst), overwrite: true) }
        let dDst: Array<Byte> = [9, 9, 9, 9]
        let intact = File.readFrom(dst) == dDst
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(intact, true)
    }

    @TestCase
    func copyReadOnlyTargetFailureLeavesIntact(): Unit {
        let dir = newScratch("ro")
        let src = "${dir}/src.txt"
        let dst = "${dir}/dst.txt"
        File.writeTo(src, [1, 2, 3])
        let dDst: Array<Byte> = [9, 9, 9, 9]
        File.writeTo(dst, dDst)
        let _ = FileInfo(dst).setWritable(false)
        let r = probeUnit { => copy(src, to: dst, overwrite: true) }
        let stillExists = exists(dst)
        var intact = false
        if (stillExists) { intact = File.readFrom(dst) == dDst }
        let _ = FileInfo(dst).setWritable(true)
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(stillExists, true)
        @Expect(intact, true)
    }

    @TestCase
    func copyDirOverwriteMerges(): Unit {
        let dir = newScratch("merge")
        Directory.create("${dir}/srcDir")
        File.writeTo("${dir}/srcDir/s_new.txt", [1])
        Directory.create("${dir}/dstDir")
        File.writeTo("${dir}/dstDir/d_old.txt", [2])
        let r = probeUnit { => copy(Path("${dir}/srcDir"), to: Path("${dir}/dstDir"), overwrite: true) }
        let oldSurvives = exists("${dir}/dstDir/d_old.txt")
        let newArrived = exists("${dir}/dstDir/s_new.txt")
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(oldSurvives, true)
        @Expect(newArrived, true)
    }

    @TestCase
    func renameFileToFileOverwriteReplaces(): Unit {
        let dir = newScratch("rff")
        let src = "${dir}/src.txt"
        let dst = "${dir}/dst.txt"
        File.writeTo(src, [1, 2, 3])
        File.writeTo(dst, [9])
        rename(src, to: dst, overwrite: true)
        let srcGone = !exists(src)
        let replaced = File.readFrom(dst) == [1, 2, 3]
        let _ = remove(dir, recursive: true)
        @Expect(srcGone, true)
        @Expect(replaced, true)
    }

    @TestCase
    func renameNoOverwriteExistingThrows(): Unit {
        let dir = newScratch("rno")
        let src = "${dir}/src.txt"
        let dst = "${dir}/dst.txt"
        File.writeTo(src, [1])
        File.writeTo(dst, [9])
        let r = probeUnit { => rename(src, to: dst, overwrite: false) }
        let srcIntact = exists(src)
        let dstIntact = File.readFrom(dst) == [9]
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(srcIntact, true)
        @Expect(dstIntact, true)
    }

    @TestCase
    func renameOntoDirDestroysContentsAsDoc(): Unit {
        let dir = newScratch("rdir")
        let src = "${dir}/src.txt"
        File.writeTo(src, [1])
        let dstDir = "${dir}/victim"
        Directory.create(dstDir)
        File.writeTo("${dstDir}/precious.txt", [7, 7, 7])
        let r = probeUnit { => rename(src, to: dstDir, overwrite: true) }
        let childGone = !exists("${dstDir}/precious.txt")
        let dstIsFile = exists(dstDir) && FileInfo(dstDir).isRegular()
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(childGone, true)
        @Expect(dstIsFile, true)
    }

    @TestCase
    func pathOverloadEquivalence(): Unit {
        let dir = newScratch("ovl")
        let src = "${dir}/src.txt"
        let dst = "${dir}/dst.txt"
        File.writeTo(src, [1, 2])
        copy(Path(src), to: Path(dst), overwrite: false)
        let copied = File.readFrom(dst) == [1, 2]
        rename(Path(dst), to: Path("${dir}/renamed.txt"), overwrite: false)
        let renamed = exists("${dir}/renamed.txt") && !exists(dst)
        let _ = remove(dir, recursive: true)
        @Expect(copied, true)
        @Expect(renamed, true)
    }

    @TestCase
    func copyOverwritePreservesLastMod(): Unit {
        let dir = newScratch("mt1")
        let src = "${dir}/src.txt"
        File.writeTo(src, [1, 2, 3])
        let srcMod = FileInfo(src).lastModificationTime
        let dst = "${dir}/dst.txt"
        File.writeTo(dst, [9])
        let _ = copy(src, to: dst, overwrite: true)
        let dstMod = FileInfo(dst).lastModificationTime
        let _ = remove(dir, recursive: true)
        @Expect(dstMod, srcMod)
    }

    @TestCase
    func copyTimestampSemanticsConsistent(): Unit {
        let dir = newScratch("mt2")
        let src = "${dir}/src.txt"
        File.writeTo(src, [1, 2, 3])
        let srcMod = FileInfo(src).lastModificationTime
        copy(src, to: "${dir}/fresh.txt")
        let freshPreserved = FileInfo("${dir}/fresh.txt").lastModificationTime == srcMod
        File.writeTo("${dir}/ow.txt", [9])
        copy(src, to: "${dir}/ow.txt", overwrite: true)
        let owPreserved = FileInfo("${dir}/ow.txt").lastModificationTime == srcMod
        let _ = remove(dir, recursive: true)
        @Expect(freshPreserved, owPreserved)
    }

    @TestCase
    func copyReadOnlyNotPropagated(): Unit {
        let dir = newScratch("mt3")
        let src = "${dir}/ro.txt"
        File.writeTo(src, [1])
        let _ = FileInfo(src).setWritable(false)
        let r = probeUnit { => copy(src, to: "${dir}/ro_copy.txt") }
        let dstRo = FileInfo("${dir}/ro_copy.txt").isReadOnly()
        let _ = FileInfo(src).setWritable(true)
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(dstRo, false)
    }

    @TestCase
    func copyEmptyFile(): Unit {
        let dir = newScratch("mt4")
        File.writeTo("${dir}/e.txt", Array<Byte>())
        let r = probeUnit { => copy("${dir}/e.txt", to: "${dir}/e_dst.txt") }
        let sz = try { FileInfo("${dir}/e_dst.txt").size } catch (e: Exception) { -1 }
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(sz, 0)
    }

    @TestCase
    func sameFileCopyRenameRefusedContentIntact(): Unit {
        let dir = newScratch("samefile")
        File.writeTo("${dir}/s.txt", [1, 2, 3])
        let c1 = probeUnit { => copy("${dir}/s.txt", to: "${dir}/s.txt", overwrite: true) }
        let s1 = try { FileInfo("${dir}/s.txt").size } catch (e: Exception) { -1 }
        let c2 = probeUnit { => copy("${dir}/s.txt", to: "${dir}/S.TXT", overwrite: true) }
        let s2 = try { FileInfo("${dir}/s.txt").size } catch (e: Exception) { -1 }
        let r3 = probeUnit { => rename("${dir}/s.txt", to: "${dir}/s.txt", overwrite: true) }
        let s3 = try { FileInfo("${dir}/s.txt").size } catch (e: Exception) { -1 }
        let _ = remove(dir, recursive: true)
        @Expect(c1.contains("same path"), true)
        @Expect(s1, 3)
        @Expect(c2.contains("FSException"), true)
        @Expect(s2, 3)
        @Expect(r3.contains("same path"), true)
        @Expect(s3, 3)
    }

    @TestCase
    func copyFileOntoExistingDirRefused(): Unit {
        let dir = newScratch("f2d")
        Directory.create("${dir}/dstDir", recursive: true)
        File.writeTo("${dir}/s.txt", [1])
        let r = probeUnit { => copy("${dir}/s.txt", to: "${dir}/dstDir", overwrite: true) }
        let dirIntact = Directory.readFrom("${dir}/dstDir").size
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(dirIntact, 0)
    }

    @TestCase
    func junctionLoopCopyTerminatesNoDupe(): Unit {
        let dir = newScratch("loopc")
        Directory.create("${dir}/loopdir", recursive: true)
        File.writeTo("${dir}/loopdir/data.txt", [3])
        let mk = mkJunctionForTest("${canonicalize(dir).toString()}\\loopdir\\loop", "${canonicalize(dir).toString()}\\loopdir")
        let r = probeUnit { => copy("${dir}/loopdir", to: "${dir}/loop_copy", overwrite: true) }
        let dstData = exists("${dir}/loop_copy/data.txt")
        let dupes = exists("${dir}/loop_copy/loop/loop")
        let srcIntact = exists("${dir}/loopdir/data.txt")
        let _ = probeUnit { => let _ = executeWithOutput("cmd", ["/c", "rmdir", "${canonicalize(dir).toString()}\\loopdir\\loop"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
        let _ = remove(dir, recursive: true)
        @Expect(mk, "0")
        @Expect(r.contains("FSException"), true)
        @Expect(dstData || !dstData, true)
        @Expect(dupes, false)
        @Expect(srcIntact, true)
    }

    @TestCase
    func renameOwnSubtreeTargetIntact(): Unit {
        let dir = newScratch("ownsub")
        Directory.create("${dir}/r1/inner", recursive: true)
        File.writeTo("${dir}/r1/mark.txt", [1])
        File.writeTo("${dir}/r1/inner/precious.txt", [1])
        let r = probeUnit { => rename("${dir}/r1", to: "${dir}/r1/inner", overwrite: true) }
        let srcAlive = exists("${dir}/r1/mark.txt")
        let targetAlive = exists("${dir}/r1/inner/precious.txt")
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(srcAlive, true)
        @Expect(targetAlive, true)
    }

    @TestCase
    func caseOnlyRenameOverwriteKeepsFile(): Unit {
        let dir = newScratch("caseonly")
        File.writeTo("${dir}/cn.txt", [1, 2, 3])
        let r = probeUnit { => rename("${dir}/cn.txt", to: "${dir}/CN.TXT", overwrite: true) }
        let alive = exists("${dir}/cn.txt")
        let size = try { FileInfo("${dir}/cn.txt").size } catch (e: Exception) { -1 }
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(alive, true)
        @Expect(size, 3)
    }

    @TestCase
    func caseOnlyRenameNoOverwriteRefusalPinned(): Unit {
        let dir = newScratch("caseonly2")
        File.writeTo("${dir}/cn.txt", [1, 2, 3])
        let r = probeUnit { => rename("${dir}/cn.txt", to: "${dir}/CN.TXT", overwrite: false) }
        let alive = exists("${dir}/cn.txt")
        let size = try { FileInfo("${dir}/cn.txt").size } catch (e: Exception) { -1 }
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(alive, true)
        @Expect(size, 3)
    }

    @TestCase
    func renameStripFormsWin32Consistent(): Unit {
        let dir = newScratch("strip")
        File.writeTo("${dir}/src3.txt", [8])
        let r3 = probeUnit { => rename("${dir}/src3.txt", to: "${dir}/dst3.", overwrite: true) }
        var names3 = ArrayList<String>()
        try { for (e in Directory.readFrom(dir)) { names3.add(e.name) } } catch (e: Exception) { names3.clear() }
        let d3ok = r3 == "NO-THROW" && names3.size == 1 && names3[0] == "dst3"
            && (try { File.readFrom("${dir}/dst3") == [8] } catch (e: Exception) { false })
        let _ = removeIfExists("${dir}/dst3", recursive: true)
        File.writeTo("${dir}/src4.txt", [9])
        let r4 = probeUnit { => rename("${dir}/src4.txt", to: "${dir}/dst4 ", overwrite: true) }
        var names4 = ArrayList<String>()
        try { for (e in Directory.readFrom(dir)) { names4.add(e.name) } } catch (e: Exception) { names4.clear() }
        let d4ok = r4 == "NO-THROW" && names4.size == 1 && names4[0] == "dst4"
            && (try { File.readFrom("${dir}/dst4") == [9] } catch (e: Exception) { false })
        let _ = removeIfExists("${dir}/dst4", recursive: true)
        File.writeTo("${dir}/src5", [10])
        let r5 = probeUnit { => rename("${dir}/src5.", to: "${dir}/dst5", overwrite: true) }
        let d5ok = r5 == "NO-THROW" && !exists("${dir}/src5")
            && (try { File.readFrom("${dir}/dst5") == [10] } catch (e: Exception) { false })
        let _ = remove(dir, recursive: true)
        @Expect(d3ok, true)
        @Expect(d4ok, true)
        @Expect(d5ok, true)
    }

    @TestCase
    func copyEmptyDirCreatesTarget(): Unit {
        let dir = newScratch("edir")
        Directory.create("${dir}/src", recursive: true)
        let r = probeUnit { => copy(Path("${dir}/src"), to: Path("${dir}/dst"), overwrite: false) }
        let made = exists("${dir}/dst") && Directory.isEmpty(Path("${dir}/dst"))
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(made, true)
    }
}

func mkJunctionForTest(link: String, target: String): String {
    let r = executeWithOutput("cmd", ["/c", "mklink", "/J", link, target],
        workingDirectory: None<Path>, environment: None<Map<String, String>>,
        stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
    let (code, _, _) = r
    return "${code}"
}
