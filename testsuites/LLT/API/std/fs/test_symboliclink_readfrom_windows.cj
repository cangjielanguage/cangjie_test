/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// (Windows)EXEC:  %compiler %cmp_opt %f -o %output %cmp_utest_opt
// (Windows)EXEC: type nul > ifile && mkdir dir1 && type nul > dir1\ifile
// (Windows)EXEC: mklink filelink ifile
// (Windows)EXEC: mklink /J junctionLink dir1
// (Windows)EXEC-PIPE: %run %run_opt %output %run_utest_opt %run_args

/**
 * Test description: Regression tests for the issue #1538 security fix in
 * CJ_FS_ReadLink (file_system_win.c). SymbolicLink.readFrom must keep working
 * for genuine NTFS symlinks and must fail cleanly (FSException, no crash, no
 * garbage path) for other reparse points such as junctions
 * (IO_REPARSE_TAG_MOUNT_POINT), whose reparse buffer layout differs from
 * SymbolicLinkReparseBuffer.
 *
 * Coverage limitation: the fix's defense-in-depth branches inside
 * CJ_FS_ReadLink cannot be triggered from LLT: writing an
 * IO_REPARSE_TAG_SYMLINK reparse point with FSCTL_SET_REPARSE_POINT requires
 * administrator privileges, and data returned by the kernel for a genuine
 * symlink is always well formed. Besides the tag check (exercised here via
 * junctions) and the success path (exercised here via a genuine symlink),
 * the LLT-unreachable branches are: a returned buffer smaller than the fixed
 * fields, a print name extending beyond the data returned by
 * DeviceIoControl, a zero-length print name, and an odd (not 2-byte aligned)
 * print name offset or length. Each of those rejections is exercised by one
 * scenario of the logic-level AddressSanitizer verification (9 scenarios)
 * recorded with the fix PR.
 */
import std.fs.*

@Test
class TestSymbolicLinkReadFromWindows {
    /*
     * Test description: readFrom on a genuine file symlink is unchanged by the fix.
     * Test API:
     * public static func readFrom(path: String, recursive!: Bool = false): Path
     */
    @TestCase
    func testValidSymlinkReadFrom(): Unit {
        @Expect(FileInfo("filelink").isSymbolicLink(), true)
        @Expect(SymbolicLink.readFrom("filelink"), Path("ifile"))
    }

    /*
     * Test description: isSymbolicLink keeps its reparse-point semantics for
     * junctions (conservative fix route: CJ_FS_IsLink is not narrowed).
     */
    @TestCase
    func testJunctionIsSymbolicLink(): Unit {
        @Expect(FileInfo("junctionLink").isSymbolicLink(), true)
    }

    /*
     * Test description: INTERIM contract for issue #1538 (conservative fix
     * route): readFrom on a junction throws FSException with the message
     * prefix produced by SymbolicLink.readFrom, instead of returning a
     * garbage path, crashing, or leaking heap memory. It must NOT throw
     * IllegalArgumentException, which is reserved for non-reparse paths.
     * NOTE: this expectation is a temporary contract. When #1519 (junction
     * target lost its drive letter) is fixed by parsing
     * MountPointReparseBuffer, this case must be updated to assert the
     * resolved target instead.
     * Test API:
     * public static func readFrom(path: String, recursive!: Bool = false): Path
     */
    @TestCase
    func testJunctionReadFromThrowsFSException(): Unit {
        var thrown = false
        try {
            let _ = SymbolicLink.readFrom("junctionLink")
        } catch (e: FSException) {
            thrown = true
            @Expect(e.message.startsWith("Failed to read symbolic link"), true)
        }
        @Expect(thrown, true)
    }

    /*
     * Test description: with recursive: true, readFrom takes the canonicalize
     * path (Path.canonicalizePath) and never calls CJ_FS_ReadLink, so a
     * junction resolves to its real target without throwing. The result must
     * equal canonicalize of the junction's target directory itself: the
     * junction is resolved to its final destination by
     * GetFinalPathNameByHandleW, which is fully canonical and therefore
     * carries the drive letter. Asserting the full canonical target (not a
     * substring) guards against regressions like #1519, where the drive
     * prefix was lost. When #1519 is fixed by parsing MountPointReparseBuffer,
     * the non-recursive readFrom path must agree with this result; add a
     * consistency assertion between both paths at that point.
     * Test API:
     * public static func readFrom(path: String, recursive!: Bool = false): Path
     * public func canonicalize(path: String): Path
     */
    @TestCase
    func testJunctionReadFromRecursiveResolvesTarget(): Unit {
        let target = SymbolicLink.readFrom("junctionLink", recursive: true)
        let targetPath = target.toString()
        @Expect(targetPath.size >= 2 && targetPath[1] == b':', true)
        @Expect(target, canonicalize("dir1"))
    }

    /*
     * Test description: std.fs.copy with a junction source goes through
     * SymbolicLink.readFrom (std/fs/common.cj) and must fail cleanly as well:
     * the exception comes from the readFrom stage and no destination is
     * created. Same interim contract as above (see #1519).
     * Test API:
     * public func copy(sourcePath: String, to!: String, overwrite!: Bool = false): Unit
     */
    @TestCase
    func testCopyFromJunctionThrowsFSException(): Unit {
        var thrown = false
        try {
            copy("junctionLink", to: "junctionCopy")
        } catch (e: FSException) {
            thrown = true
            @Expect(e.message.startsWith("Failed to read symbolic link"), true)
        }
        @Expect(thrown, true)
        @Expect(exists("junctionCopy"), false)
    }
}
