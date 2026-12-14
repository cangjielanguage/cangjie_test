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
import std.sync.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestFsRemoveIfExistsContract {
    @TestCase
    func removeIfExistsConcurrentNoThrow(): Unit {
        let dir = "./hlt_rie_scratch"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let f = "${dir}/race.txt"
        var throws = 0
        for (_ in 0..20) {
            File.writeTo(f, [82])
            let futures = ArrayList<Future<String>>()
            for (_ in 0..8) {
                futures.add(spawn {
                    var ex = "NO-THROW"
                    try {
                        let _ = removeIfExists(f)
                    } catch (e: Exception) {
                        ex = e.toString()
                    }
                    ex
                })
            }
            for (fu in futures) {
                if (!fu.get().contains("NO-THROW")) { throws += 1 }
            }
        }
        let _ = removeIfExists(dir, recursive: true)
        @Expect(throws, 0)
    }
}
