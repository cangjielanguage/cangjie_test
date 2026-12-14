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
import std.io.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

class WalkOrderProbe {
    var visited: Int64 = 0
    var names: String = ""
}

@Test
class TestFsWalkDocContract {
    @TestCase
    func walkNonRecursiveTopLevelOnly(): Unit {
        let dir = "./hlt_walkdoc_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create("${dir}/srcdir", recursive: true)
        File.writeTo("${dir}/srcdir/a.txt", [97])
        File.writeTo("${dir}/srcdir/z.txt", [122])
        Directory.create("${dir}/srcdir/sub", recursive: true)
        File.writeTo("${dir}/srcdir/sub/s1.txt", [49])
        File.writeTo("${dir}/srcdir/sub/s2.txt", [50])
        File.writeTo("${dir}/srcdir/sub/s3.txt", [51])
        let wp = WalkOrderProbe()
        Directory.walk("${dir}/srcdir", { fi: FileInfo =>
            wp.visited += 1
            wp.names += fi.name + ";"
            return true
        })
        @Expect(wp.visited, 3)
        @Expect(wp.names.contains("a.txt"), true)
        @Expect(wp.names.contains("z.txt"), true)
        @Expect(wp.names.contains("sub"), true)
        @Expect(wp.names.contains("s1.txt"), false)
        let _ = removeIfExists(dir, recursive: true)
    }

    @TestCase
    func readFromEntriesComplete(): Unit {
        let dir = "./hlt_walkdoc_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        File.writeTo("${dir}/z.txt", [122])
        File.writeTo("${dir}/a.txt", [97])
        File.writeTo("${dir}/m.txt", [109])
        let es = Directory.readFrom(dir)
        @Expect(es.size, 3)
        var names = ArrayList<String>()
        for (e in es) {
            names.add(e.name)
        }
        names.sort()
        var order = ""
        for (n in names) {
            order += n + ";"
        }
        @Expect(order, "a.txt;m.txt;z.txt;")
        let _ = removeIfExists(dir, recursive: true)
    }
}
