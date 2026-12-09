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
    let dir = "./hlt_attr_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

@Test
class TestFsAttr {
    @TestCase
    func canExecuteExtensionBased(): Unit {
        let dir = newScratch("exe")
        File.writeTo("${dir}/app.exe", [1])
        File.writeTo("${dir}/note.txt", [1])
        let exe = FileInfo("${dir}/app.exe").canExecute()
        let txt = FileInfo("${dir}/note.txt").canExecute()
        let _ = remove(dir, recursive: true)
        @Expect(exe, true)
        @Expect(txt, false)
    }

    @TestCase
    func setExecutableWindowsNoop(): Unit {
        let dir = newScratch("sexec")
        File.writeTo("${dir}/a.txt", [1])
        let info = FileInfo("${dir}/a.txt")
        let ret = info.setExecutable(true)
        let _ = remove(dir, recursive: true)
        @Expect(ret, false)
    }

    @TestCase
    func setReadableArgMirror(): Unit {
        let dir = newScratch("sread")
        File.writeTo("${dir}/a.txt", [1])
        let info = FileInfo("${dir}/a.txt")
        let rt = info.setReadable(true)
        let rf = info.setReadable(false)
        let _ = info.setReadable(true)
        let _ = remove(dir, recursive: true)
        @Expect(rt, true)
        @Expect(rf, false)
    }

    @TestCase
    func driveRootParentNone(): Unit {
        let info = FileInfo("C:\\")
        @Expect(info.isDirectory(), true)
        @Expect(info.parentDirectory.isNone(), true)
    }

    @TestCase
    func hardlinkEdgeRefusals(): Unit {
        let dir = newScratch("hl")
        File.writeTo("${dir}/src.txt", [1])
        File.writeTo("${dir}/existing.txt", [2])
        let r1 = probeUnit { => HardLink.create("${dir}/existing.txt", to: "${dir}/src.txt") }
        let r2 = probeUnit { => HardLink.create("D:\\hlt_hl_probe.txt", to: canonicalize("${dir}/src.txt").toString()) }
        let _ = probeUnit { => remove("D:\\hlt_hl_probe.txt") }
        let _ = remove(dir, recursive: true)
        @Expect(r1.contains("FSException"), true)
        @Expect(r2.contains("FSException"), true)
    }

    @TestCase
    func isHiddenReadsWindowsHiddenAttribute(): Unit {
        let dir = newScratch("hidden")
        File.writeTo("${dir}/h.txt", [1])
        let r = executeWithOutput("cmd", ["/c", "attrib", "+h",
            canonicalize("${dir}/h.txt").toString()],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
        let (code, _, _) = r
        let attrHidden = FileInfo("${dir}/h.txt").isHidden()
        File.writeTo("${dir}/.dotfile.txt", [1])
        let dotHidden = FileInfo("${dir}/.dotfile.txt").isHidden()
        let _ = remove(dir, recursive: true)
        @Expect(code, 0)
        @Expect(attrHidden, true)
        @Expect(dotHidden, false)
    }

    func attrib(args: Array<String>): Int64 {
        let r = executeWithOutput("cmd", args,
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
        return r[0]
    }

    @TestCase
    func readonlyFileRemovalRefusedIntact(): Unit {
        let dir = newScratch("rofile")
        File.writeTo("${dir}/ro.txt", [1])
        let abs = canonicalize("${dir}/ro.txt").toString()
        let _ = attrib(["/c", "attrib", "+r", abs])
        let a1 = probeUnit { => remove("${dir}/ro.txt", recursive: false) }
        let alive1 = exists("${dir}/ro.txt")
        let a3 = probeUnit { => remove("${dir}/ro.txt", recursive: true) }
        let alive3 = exists("${dir}/ro.txt")
        let _ = attrib(["/c", "attrib", "-r", abs])
        let _ = remove(dir, recursive: true)
        @Expect(a1.contains("-5"), true)
        @Expect(alive1, true)
        @Expect(a3.contains("-5"), true)
        @Expect(alive3, true)
    }

    @TestCase
    func readonlyDirContentFacePins(): Unit {
        let dir = newScratch("rodir")
        let abs = canonicalize(dir).toString()
        Directory.create("${dir}/rodir2", recursive: true)
        let _ = attrib(["/c", "attrib", "+r", "${abs}\\rodir2"])
        let b1 = probeUnit { => File.create("${dir}/rodir2/inside.txt") }
        let created = exists("${dir}/rodir2/inside.txt")
        let b2 = probeUnit { => remove("${dir}/rodir2/inside.txt", recursive: false) }
        let gone = !exists("${dir}/rodir2/inside.txt")
        File.writeTo("${dir}/src.txt", [1])
        let b3 = probeUnit { => copy("${dir}/src.txt", to: "${dir}/rodir2/copied.txt", overwrite: true) }
        let copied = exists("${dir}/rodir2/copied.txt")
        let b4 = probeUnit { => rename("${dir}/rodir2", to: "${dir}/rodir2_renamed", overwrite: false) }
        let renamed = exists("${dir}/rodir2_renamed")
        let _ = attrib(["/c", "attrib", "-r", "${abs}\\rodir2_renamed"])
        let _ = remove(dir, recursive: true)
        @Expect(b1, "NO-THROW")
        @Expect(created, true)
        @Expect(b2, "NO-THROW")
        @Expect(gone, true)
        @Expect(b3, "NO-THROW")
        @Expect(copied, true)
        @Expect(b4, "NO-THROW")
        @Expect(renamed, true)
    }

    @TestCase
    func setWritableOnDirectoryReturnsFalse(): Unit {
        let dir = newScratch("rodirapi")
        Directory.create("${dir}/d", recursive: true)
        let info = FileInfo("${dir}/d")
        let ret = info.setWritable(false)
        let stillWritable = probeUnit { => File.create("${dir}/d/x.txt") }
        let _ = remove(dir, recursive: true)
        @Expect(ret, false)
        @Expect(stillWritable, "NO-THROW")
    }

    @TestCase
    func setWritableRoundtripImmediacy(): Unit {
        let dir = newScratch("rt")
        File.writeTo("${dir}/f.txt", [1, 2, 3])
        let info = FileInfo("${dir}/f.txt")
        let d1 = info.setWritable(false)
        let denied = probeUnit { => let f = File("${dir}/f.txt", OpenMode.Write); f.close() }
        let d2 = info.setWritable(true)
        let allowed = probeUnit { => let f = File("${dir}/f.txt", OpenMode.Write); f.close() }
        let _ = remove(dir, recursive: true)
        @Expect(d1, true)
        @Expect(denied.contains("FSException"), true)
        @Expect(d2, true)
        @Expect(allowed, "NO-THROW")
    }

    @TestCase
    func hiddenAttrJudgmentFace(): Unit {
        let dir = newScratch("hface")
        File.writeTo("${dir}/h.txt", [9])
        let _ = attrib(["/c", "attrib", "+h", canonicalize("${dir}/h.txt").toString()])
        let ex = exists("${dir}/h.txt")
        let sz = try { FileInfo("${dir}/h.txt").size } catch (e: Exception) { -1 }
        let op = probeUnit { => let f = File("${dir}/h.txt", OpenMode.Read); f.close() }
        let _ = attrib(["/c", "attrib", "-h", canonicalize("${dir}/h.txt").toString()])
        let _ = remove(dir, recursive: true)
        @Expect(ex, true)
        @Expect(sz, 1)
        @Expect(op, "NO-THROW")
    }
}
