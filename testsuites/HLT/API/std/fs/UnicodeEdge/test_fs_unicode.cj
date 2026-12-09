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

func newScratch(name: String): String {
    let dir = "./hlt_uni_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

@When[os == "Windows"]
@Test
class TestFsUnicode {
    @TestCase
    func cjkRoundtripCopyRename(): Unit {
        let dir = newScratch("cjk")
        let cn = "${dir}/中文文件名.txt"
        let data: Array<Byte> = [201, 178, 230, 150, 135]
        let w = probeUnit { => File.writeTo(cn, data) }
        let readOk = try { File.readFrom(cn) == data } catch (e: Exception) { false }
        let cp = probeUnit { => copy(cn, to: "${dir}/副本.txt") }
        let rn = probeUnit { => rename("${dir}/副本.txt", to: "${dir}/重命名.txt") }
        let renamed = exists("${dir}/重命名.txt")
        let _ = remove(dir, recursive: true)
        @Expect(w, "NO-THROW")
        @Expect(readOk, true)
        @Expect(cp, "NO-THROW")
        @Expect(rn, "NO-THROW")
        @Expect(renamed, true)
    }

    @TestCase
    func emojiRoundtrip(): Unit {
        let dir = newScratch("emoji")
        let em = "${dir}/📄文档😀.txt"
        let w = probeUnit { => File.writeTo(em, [1]) }
        let sz = try { File.readFrom(em).size } catch (e: Exception) { -1 }
        let _ = remove(dir, recursive: true)
        @Expect(w, "NO-THROW")
        @Expect(sz, 1)
    }

    @TestCase
    func nfcNfdDistinctEntries(): Unit {
        let dir = newScratch("nfc")
        let nfc = "${dir}/caf\u{00E9}.txt"
        let nfd = "${dir}/cafe\u{0301}.txt"
        let wa = probeUnit { => File.writeTo(nfc, [1]) }
        let wb = probeUnit { => File.writeTo(nfd, [2]) }
        var cafEntries = 0
        for (e in Directory.readFrom(dir)) {
            if (e.name.startsWith("caf")) { cafEntries += 1 }
        }
        let _ = remove(dir, recursive: true)
        @Expect(wa, "NO-THROW")
        @Expect(wb, "NO-THROW")
        @Expect(cafEntries, 2)
    }

    @TestCase
    func joinThenOpenUnicode(): Unit {
        let dir = newScratch("join")
        File.writeTo("${dir}/重命名.txt", [1, 2, 3, 4, 5])
        let j = Path(dir).join("重命名.txt")
        let sz = try { File.readFrom(j.toString()).size } catch (e: Exception) { -1 }
        let _ = remove(dir, recursive: true)
        @Expect(sz, 5)
    }

    @TestCase
    func unicodeCharsUnderByteLimitOk(): Unit {
        let dir = newScratch("chars")
        var midCn = ""
        for (i in 0..95) { midCn += "文" }
        midCn += ".txt"
        let p = "${dir}/${midCn}"
        let w = probeUnit { => File.writeTo(p, [1]) }
        let ok = exists(p)
        let _ = remove(dir, recursive: true)
        @Expect(w, "NO-THROW")
        @Expect(ok, true)
    }

    @TestCase
    func crossVolumeRenameFallback(): Unit {
        var dRoot = ""
        for (c in ["D:\\", "E:\\", "F:\\"]) {
            let r = probeUnit {
                Directory.create("${c}hlt_xdrv_probe")
                remove("${c}hlt_xdrv_probe")
            }
            if (r == "NO-THROW") { dRoot = c; break }
        }
        if (dRoot == "") {
            @Expect(true, true)
            return
        }
        let dst = "${dRoot}hlt_xdrv_work"
        let _ = probeUnit { => removeIfExists(dst, recursive: true) }
        Directory.create(dst)
        let dir = newScratch("xdrv")
        File.writeTo("${dir}/f.txt", [1, 2, 3])
        let rf = probeUnit { => rename("${dir}/f.txt", to: "${dst}/f.txt") }
        let arrived = exists("${dst}/f.txt")
        File.writeTo("${dir}/f2.txt", [1, 2, 3])
        let cf = probeUnit { => copy("${dir}/f2.txt", to: "${dst}/f_copy.txt") }
        let cArrived = try { File.readFrom("${dst}/f_copy.txt") == [1, 2, 3] } catch (e: Exception) { false }
        Directory.create("${dir}/sub")
        File.writeTo("${dir}/sub/inner.txt", [4])
        File.writeTo("${dir}/f2.txt", [1, 2, 3])
        let rd = probeUnit { => rename("${dir}/sub", to: "${dst}/sub") }
        let dirStill = exists("${dir}/sub")
        let _ = probeUnit { => removeIfExists(dst, recursive: true) }
        let _ = remove(dir, recursive: true)
        @Expect(rf, "NO-THROW")
        @Expect(arrived, true)
        @Expect(cf, "NO-THROW")
        @Expect(cArrived, true)
        @Expect(rd.contains("FSException"), true)
        @Expect(dirStill, true)
    }
}
