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

func probeListing(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

func newListScratch(name: String): String {
    let dir = "./hlt_dir_listing_scratch_${name}"
    let _ = removeIfExists(dir, recursive: true)
    Directory.create(dir, recursive: true)
    return dir
}

@Test
class TestFsDirListing {
    @TestCase
    func readFromListingContract(): Unit {
        let base = newListScratch("main")
        Directory.create("${base}/sub", recursive: true)
        Directory.create("${base}/emptydir")
        File.writeTo("${base}/a.txt", [1, 2, 3])
        File.writeTo("${base}/sub/inner.txt", [4, 5])
        let r = probeListing { =>
            let entries = Directory.readFrom(base)
            @Expect(entries.size, 3)
            var hasFile = false
            var hasSub = false
            var hasEmpty = false
            for (fi in entries) {
                if (fi.name == "a.txt" && fi.isRegular() && fi.size == 3) { hasFile = true }
                if (fi.name == "sub" && fi.isDirectory()) { hasSub = true }
                if (fi.name == "emptydir" && fi.isDirectory()) { hasEmpty = true }
            }
            @Expect(hasFile, true)
            @Expect(hasSub, true)
            @Expect(hasEmpty, true)
            let subEntries = Directory.readFrom("${base}/sub")
            @Expect(subEntries.size, 1)
            @Expect(subEntries[0].name, "inner.txt")
            @Expect(subEntries[0].isRegular(), true)
            @Expect(subEntries[0].size, 2)
            let emptyEntries = Directory.readFrom("${base}/emptydir")
            @Expect(emptyEntries.size, 0)
        }
        let _ = removeIfExists(base, recursive: true)
        @Expect(r, "NO-THROW")
    }
}
