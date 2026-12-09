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
    let dir = "./hlt_rm_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

@Test
class TestFsRemove {
    @TestCase
    func removeRecursivePlain(): Unit {
        let dir = newScratch("plain")
        Directory.create("${dir}/x/y", recursive: true)
        File.writeTo("${dir}/a.txt", [1])
        File.writeTo("${dir}/x/y/b.txt", [2])
        let r = probeUnit { => remove(dir, recursive: true) }
        @Expect(r, "NO-THROW")
        @Expect(exists(dir), false)
    }

    @TestCase
    func removeMissingThrowsAndRemoveIfExists(): Unit {
        let dir = newScratch("miss")
        let gone = "${dir}/gone.txt"
        let r1 = probeUnit { => remove(gone) }
        let if1 = removeIfExists(gone)
        File.writeTo(gone, [1])
        let if2 = removeIfExists(gone)
        let if3 = removeIfExists(gone)
        let _ = remove(dir, recursive: true)
        @Expect(r1.contains("FSException"), true)
        @Expect(if1, false)
        @Expect(if2, true)
        @Expect(if3, false)
    }

    @TestCase
    func removeNonEmptyNoRecursiveThrows(): Unit {
        let dir = newScratch("nonrec")
        File.writeTo("${dir}/a.txt", [1])
        let r = probeUnit { => remove(dir) }
        let intact = exists("${dir}/a.txt")
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(intact, true)
    }

    @TestCase
    func removeRecursiveReadOnlyThrows(): Unit {
        let dir = newScratch("rofull")
        Directory.create("${dir}/sub")
        File.writeTo("${dir}/normal.txt", [1])
        File.writeTo("${dir}/sub/inner.txt", [2])
        let ro = "${dir}/ro.txt"
        File.writeTo(ro, [3])
        let roInfo = FileInfo(ro)
        let _ = roInfo.setWritable(false)
        let r = probeUnit { => remove(dir, recursive: true) }
        let _ = probeUnit { => let _ = roInfo.setWritable(true) }
        let _ = probeUnit { => remove(dir, recursive: true) }
        @Expect(r.contains("FSException"), true)
    }

    @TestCase
    func dotFinalComponentNeverDeletesContents(): Unit {
        let dir1 = newScratch("dot1")
        Directory.create("${dir1}/inner", recursive: true)
        File.writeTo("${dir1}/inner/precious.txt", [1])
        let r1 = probeUnit { => remove("${dir1}\\inner\\.", recursive: true) }
        let innerAlive1 = exists("${dir1}/inner")
        let preciousAlive1 = exists("${dir1}/inner/precious.txt")
        let _ = probeUnit { => removeIfExists(dir1, recursive: true) }
        @Expect(r1.contains("FSException"), true)
        @Expect(preciousAlive1, true)

        let dir2 = newScratch("dot2")
        Directory.create("${dir2}/inner", recursive: true)
        File.writeTo("${dir2}/inner/precious.txt", [1])
        let r2 = probeUnit { => remove("${dir2}/./", recursive: true) }
        let preciousAlive2 = exists("${dir2}/inner/precious.txt")
        let _ = probeUnit { => removeIfExists(dir2, recursive: true) }
        @Expect(r2.contains("FSException"), true)
        @Expect(preciousAlive2, true)
    }

    @TestCase
    func removeDirTrailingSlashAccepted(): Unit {
        let dir = newScratch("tslash")
        Directory.create("${dir}/d1", recursive: true)
        File.writeTo("${dir}/d1/f.txt", [1])
        let r1 = probeUnit { => remove("${dir}/d1/", recursive: true) }
        let d1Gone = !exists("${dir}/d1")
        Directory.create("${dir}/d2", recursive: true)
        File.writeTo("${dir}/d2/f.txt", [1])
        let r2 = probeUnit { => remove("${dir}\\d2\\", recursive: true) }
        let d2Gone = !exists("${dir}/d2")
        let _ = remove(dir, recursive: true)
        @Expect(r1, "NO-THROW")
        @Expect(d1Gone, true)
        @Expect(r2, "NO-THROW")
        @Expect(d2Gone, true)
    }

    @TestCase
    func removeDotDotParentRemovesParent(): Unit {
        let dir = newScratch("dotdot")
        Directory.create("${dir}/sub/y", recursive: true)
        File.writeTo("${dir}/sub/y/f.txt", [1])
        let r = probeUnit { => remove("${dir}/sub/y/..", recursive: true) }
        let subGone = !exists("${dir}/sub")
        let yGone = !exists("${dir}/sub/y")
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(subGone, true)
        @Expect(yGone, true)
    }

    @TestCase
    func removeEmptyStringRefused(): Unit {
        let r1 = probeUnit { => remove("", recursive: true) }
        let r2 = probeUnit { => remove(Path(""), recursive: true) }
        @Expect(r1.contains("IllegalArgumentException"), true)
        @Expect(r2.contains("IllegalArgumentException"), true)
    }

    @TestCase
    func removeRecursiveReadonlyDirFaceLocked(): Unit {
        let dir = newScratch("rodir")
        Directory.create("${dir}/rodir/sub", recursive: true)
        File.writeTo("${dir}/rodir/child.txt", [1])
        File.writeTo("${dir}/rodir/sub/grand.txt", [2])
        let _ = probeUnit { => let _ = executeWithOutput("cmd", ["/c", "attrib", "+r", "${dir}\\rodir"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
        let r = probeUnit { => remove("${dir}/rodir", recursive: true) }
        let dirAlive = exists("${dir}/rodir")
        let childAlive = exists("${dir}/rodir/child.txt")
        let grandAlive = exists("${dir}/rodir/sub/grand.txt")
        let _ = probeUnit { => let _ = executeWithOutput("cmd", ["/c", "attrib", "-r", "${dir}\\rodir"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(dirAlive, true)
        @Expect(childAlive, false)
        @Expect(grandAlive, false)
    }

    @TestCase
    func removeConcurrentWriterStressLite(): Unit {
        let dir = newScratch("stress")
        let canary = "${dir}/canary.txt"
        File.writeTo(canary, [42])
        var violations = 0
        for (round in 0..3) {
            let victim = "${dir}/victim"
            let _ = probeUnit { => removeIfExists(victim, recursive: true) }
            Directory.create("${victim}/sub", recursive: true)
            File.writeTo("${victim}/sub/f.txt", [1])
            let v = victim
            let writer = spawn {
                for (i in 0..50) {
                    let _ = probeUnit { => File.writeTo("${v}/sub/w_${i}.txt", [1]) }
                }
                0
            }
            let _ = probeUnit { => remove(victim, recursive: true) }
            let _ = writer.get()
            let c = try { File.readFrom(canary) == [42] } catch (e: Exception) { false }
            if (!c) { violations += 1 }
        }
        let _ = remove(dir, recursive: true)
        @Expect(violations, 0)
    }
}
