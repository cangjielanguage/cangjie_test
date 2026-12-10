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

@Test
class TestFsPathEqHash {
    @TestCase
    func pathEqNormalizationFaces(): Unit {
        @Expect(Path("a//b") == Path("a/b"), true)
        @Expect(Path("a\\b") == Path("a/b"), true)
        @Expect(Path("./a/b") == Path("a/b"), true)
        @Expect(Path("a/b") == Path("a/b/"), true)
        @Expect(Path("a/b") == Path("a//b/"), true)
    }

    @TestCase
    func pathEqHashMapHashSetCollapse(): Unit {
        let m = HashMap<Path, Int64>()
        m[Path("a//b")] = 1
        m[Path("a/b")] = 2
        @Expect(m.size, 1)
        @Expect(m.get(Path("a/b")), Some(2))
        @Expect(m.get(Path("a//b")), Some(2))
        m[Path("./a/b")] = 3
        @Expect(m.size, 1)
        let s = HashSet<Path>()
        s.add(Path("x//y"))
        s.add(Path("x/y"))
        @Expect(s.size, 1)
    }
}
