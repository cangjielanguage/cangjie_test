/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode -o %output %f --mock=off %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.fs.*
import std.io.*
import std.unittest.*
import std.unittest.common.*
import std.unittest.testmacro.*

@Test
class Test_TC_LMAPI_FS_PATH {
    // FS-003/010: init from a region string and toString roundtrip
    @TestCase
    func initAndToString(): Unit {
        let raw: String @local! = "data/item.txt"
        let value: Path @local! = Path(raw) @local!
        @Expect(String(value.toString()) == "data/item.txt")
    }

    // FS-004/005: parent and fileName projections
    @TestCase
    func parentAndFileName(): Unit {
        let raw: String @local! = "data/item.txt"
        let value: Path @local! = Path(raw) @local!
        let parent: Path @local! = value.parent
        @Expect(String(parent.toString()) == "data")
        let name: String @local? = value.fileName
        @Expect(String(name) == "item.txt")
    }

    // FS-006: isAbsolute over a shared view (relative) and an absolute path
    @TestCase
    func isAbsoluteFaces(): Unit {
        let raw: String @local! = "data/item.txt"
        let value: Path @local! = Path(raw) @local!
        let view: Path @local? = value
        @Expect(view.isAbsolute(), false)
        let abs: Path @local! = Path("/data/item.txt") @local!
        @Expect(abs.isAbsolute(), true)
    }

    // FS-007/008: join with a region String and with a Path; the joined string spelling is
    // platform-dependent, so the composite is pinned through its projections and the two
    // overloads agree on the produced string
    @TestCase
    func joinOverloads(): Unit {
        let base: Path @local! = Path("data") @local!
        let leaf: String @local! = "item.txt"
        let viaString = base.join(leaf)
        let viaPath = base.join(Path(leaf) @local!)
        @Expect(String(viaString.fileName), "item.txt")
        @Expect(String(viaString.parent.toString()), "data")
        @Expect(String(viaString.toString()) == String(viaPath.toString()), true)
    }

    // constraint: joining an absolute path is rejected with FSException
    @TestCase
    func joinAbsoluteConstraint(): Unit {
        let base: Path @local! = Path("data") @local!
        let absLeaf: Path @local! = Path("/abs/x") @local!
        var e = @ExpectThrows[FSException](base.join(absLeaf))
        @Expect(e?.message, Some("The input path `/abs/x` cannot be an absolute path!"))
    }

    // FS-009: isEmpty on an empty raw path and a non-empty one
    @TestCase
    func isEmptyFaces(): Unit {
        let emptyRaw: String @local! = ""
        @Expect(Path(emptyRaw) @local!.isEmpty(), true)
        @Expect(Path("x") @local!.isEmpty(), false)
    }
}
