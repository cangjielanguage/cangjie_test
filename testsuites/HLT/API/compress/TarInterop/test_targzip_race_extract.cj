/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.fs.*
import std.io.*
import stdx.compress.*
import stdx.compress.tar.*
import std.io.*
import std.sync.*
import std.unittest.*
import std.unittest.testmacro.*

func makeStaging(parent: String, tag: String, contentA: String): Unit {
    try { removeIfExists(Path(parent), recursive: true) } catch (e: Exception) { }
    Directory.create(Path(parent))
    let dir = parent + "/stage"
    try { removeIfExists(Path(dir), recursive: true) } catch (e: Exception) { }
    Directory.create(Path(dir))
    File.writeTo(Path(dir + "/same.txt"), contentA.toArray())
    File.writeTo(Path(dir + "/other_" + tag + ".txt"), ("OTHER-" + tag).toArray())
    Directory.create(Path(dir + "/sub"))
    File.writeTo(Path(dir + "/sub/leaf.txt"), ("LEAF-" + tag).toArray())
}

@Test
class TestTargzipRaceExtract {
    @TestCase
    func twoThreadsExtractSameDestStayValid(): Unit {
        let root = "race_hlt"
        try { removeIfExists(Path(root), recursive: true) } catch (e: Exception) { }
        Directory.create(Path(root))
        var otherEscapes: Int64 = 0
        var corrupt: Int64 = 0
        var round: Int64 = 0
        while (round < 5) {
            try { removeIfExists(Path(root), recursive: true) } catch (e: Exception) { }
            Directory.create(Path(root))
            let contentA = "SAME-CONTENT-A-" + round.toString()
            let contentB = "SAME-CONTENT-B-" + round.toString()
            makeStaging(root + "/pa", "a", contentA)
            makeStaging(root + "/pb", "b", contentB)
            TarGzip.archive(fromDir: Path(root + "/pa/stage"), filter: {_: Path => true},
                destFile: Path(root + "/a.tar.gz"), includeBaseDirectory: true)
            TarGzip.archive(fromDir: Path(root + "/pb/stage"), filter: {_: Path => true},
                destFile: Path(root + "/b.tar.gz"), includeBaseDirectory: true)
            let dest = root + "/dest"
            Directory.create(Path(dest))
            let statusA = AtomicInt64(0)
            let statusB = AtomicInt64(0)
            let fa = spawn {
                try {
                    TarGzip.extract(fromTarGzip: root + "/a.tar.gz", destDir: dest, overwrite: true)
                    statusA.store(1)
                } catch (e: TarException) { statusA.store(2) }
                catch (e: FSException) { statusA.store(3) }
                catch (e: IOException) { statusA.store(4) }
                catch (e: Exception) { statusA.store(9) }
            }
            let fb = spawn {
                try {
                    TarGzip.extract(fromTarGzip: root + "/b.tar.gz", destDir: dest, overwrite: true)
                    statusB.store(1)
                } catch (e: TarException) { statusB.store(2) }
                catch (e: FSException) { statusB.store(3) }
                catch (e: IOException) { statusB.store(4) }
                catch (e: Exception) { statusB.store(9) }
            }
            fa.get()
            fb.get()
            if (statusA.load() == 9 || statusB.load() == 9) { otherEscapes += 1 }
            let pSame = dest + "/stage/same.txt"
            if (exists(Path(pSame))) {
                let sa = String.fromUtf8(File.readFrom(Path(pSame)))
                if (sa != contentA && sa != contentB) { corrupt += 1 }
            } else {
                corrupt += 1
            }
            let pLeaf = dest + "/stage/sub/leaf.txt"
            if (exists(Path(pLeaf))) {
                let c = String.fromUtf8(File.readFrom(Path(pLeaf)))
                if (c != "LEAF-a" && c != "LEAF-b") { corrupt += 1 }
            } else {
                corrupt += 1
            }
            round += 1
        }
        @Assert(otherEscapes, 0)
        @Assert(corrupt, 0)
    }
}
