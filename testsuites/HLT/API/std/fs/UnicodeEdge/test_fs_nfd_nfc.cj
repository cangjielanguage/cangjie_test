/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// (!host_mac)EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// (!host_mac)RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.fs.*
import std.io.*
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

@Test
class TestFsNfdNfc {
    @TestCase
    func nfcNfdByteDistinctJudgmentFamily(): Unit {
        let dir = "./hlt_nfdnfc_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let nfc = "caf\u{00e9}1.txt"
        let nfd = "cafe\u{0301}1.txt"
        @Expect(probeUnit { => File.writeTo("${dir}/${nfc}", [65]) }.contains("NO-THROW"), true)
        @Expect(probeUnit { => File.writeTo("${dir}/${nfd}", [66]) }.contains("NO-THROW"), true)
        @Expect(exists("${dir}/${nfc}") && exists("${dir}/${nfd}"), true)
        let es = Directory.readFrom(dir)
        @Expect(es.size, 2)
        var hasNfc = false
        var hasNfd = false
        for (e in es) {
            if (e.name == nfc) { hasNfc = true }
            if (e.name == nfd) { hasNfd = true }
        }
        @Expect(hasNfc && hasNfd, true)
        @Expect(canonicalize("${dir}/${nfc}").toString().contains(nfc), true)
        @Expect(canonicalize("${dir}/${nfd}").toString().contains(nfd), true)
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func nfcNfdRenameRemoveIndependence(): Unit {
        let dir = "./hlt_nfdnfc_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let nfc = "caf\u{00e9}2.txt"
        let nfd = "cafe\u{0301}2.txt"
        File.writeTo("${dir}/${nfc}", [65, 65])
        File.writeTo("${dir}/${nfd}", [66])
        @Expect(probeUnit { => rename("${dir}/${nfc}", to: "${dir}/ren\u{00e9}.txt") }.contains("NO-THROW"), true)
        @Expect(exists("${dir}/${nfd}"), true)
        @Expect(probeUnit { => remove("${dir}/${nfd}") }.contains("NO-THROW"), true)
        @Expect(exists("${dir}/${nfd}"), false)
        @Expect(File.readFrom("${dir}/ren\u{00e9}.txt") == [65, 65], true)
        let dNfc = "${dir}/d\u{00e9}"
        let dNfd = "${dir}/de\u{0301}"
        Directory.create(dNfc, recursive: true)
        Directory.create(dNfd, recursive: true)
        @Expect(exists(dNfc) && exists(dNfd), true)
        let _ = removeIfExists(dir, recursive: true)
    }
}
