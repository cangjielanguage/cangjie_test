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

func findSecondDrive(): String {
    for (c in ["D:\\", "E:\\", "F:\\"]) {
        let probeDir = "${c}hlt_vol_probe"
        let r = probeUnit { => Directory.create(probeDir) }
        if (r == "NO-THROW") {
            return probeDir
        }
    }
    return ""
}

func newScratch(name: String): String {
    let dir = "./hlt_vol_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

@Test
class TestFsVolume {
    @TestCase
    func xvolRenameOverwriteReplace(): Unit {
        let d = findSecondDrive()
        if (d == "") { println("SKIP: no second drive"); return }
        let dir = newScratch("xro")
        File.writeTo("${dir}/xs.txt", [1])
        File.writeTo("${d}\\dst.txt", [9, 9, 9])
        let r = probeUnit { => rename("${dir}/xs.txt", to: "${d}\\dst.txt", overwrite: true) }
        let first = try { Int64(File.readFrom("${d}\\dst.txt")[0]) } catch (e: Exception) { -1 }
        let srcGone = !exists("${dir}/xs.txt")
        let _ = removeIfExists("${d}\\dst.txt")
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(first, 1)
        @Expect(srcGone, true)
    }

    @TestCase
    func xvolRenameMtimePreserved(): Unit {
        let d = findSecondDrive()
        if (d == "") { println("SKIP: no second drive"); return }
        let dir = newScratch("xm")
        File.writeTo("${dir}/xm.txt", [1])
        let srcM = FileInfo("${dir}/xm.txt").lastModificationTime
        let r = probeUnit { => rename("${dir}/xm.txt", to: "${d}\\xm_d.txt", overwrite: false) }
        let dstM = FileInfo("${d}\\xm_d.txt").lastModificationTime
        let _ = removeIfExists("${d}\\xm_d.txt")
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(dstM, srcM)
    }

    @TestCase
    func xvolCopyOverwriteMtimePreserved(): Unit {
        let d = findSecondDrive()
        if (d == "") { println("SKIP: no second drive"); return }
        let dir = newScratch("xc")
        File.writeTo("${dir}/xc.txt", [1])
        sleep(Duration.millisecond * 1200)
        File.writeTo("${dir}/xc.txt", [2])
        let srcM = FileInfo("${dir}/xc.txt").lastModificationTime
        File.writeTo("${d}\\xc_d.txt", [9])
        let r = probeUnit { => copy("${dir}/xc.txt", to: "${d}\\xc_d.txt", overwrite: true) }
        let dstM = FileInfo("${d}\\xc_d.txt").lastModificationTime
        let _ = removeIfExists("${d}\\xc_d.txt")
        let _ = remove(dir, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(dstM, srcM)
    }
}
