/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// (Unix) EXEC:  %compiler %cmp_opt %f -o %output %cmp_utest_opt
// (Unix) EXEC: %run %run_opt %output %run_utest_opt
import std.fs.*

/*
 * Security regression test for the copy() suffix variant of issue #1499
 * (CWE-59): on POSIX, "link/" and "link/." both make lstat resolve *through*
 * a symbolic link, so a suffixed spelling of a symlink source used to be
 * classified as a directory and dispatched into Directory.copy, which
 * canonicalizes through the link and deep-copies the link target — an
 * information-disclosure vector for any file the caller can read.
 *
 * After the fix, copy() strips resolution-changing suffixes from the source
 * and destination spellings before classification, so a suffixed spelling
 * behaves exactly like its unsuffixed sibling (the link is copied as a link).
 */
@Test
class FsCopySymlinkSecurityTest {
    func touch(p: String): Unit {
        let f = File(p, OpenMode.Write)
        f.close()
    }

    func makeVictim(base: String, count: Int64): Unit {
        Directory.create(base, recursive: true)
        Directory.create(base + "/victim", recursive: true)
        for (i in 0..count) {
            touch(base + "/victim/s" + i.toString())
        }
    }

    func sentinelsAlive(base: String, count: Int64): Bool {
        for (i in 0..count) {
            if (!exists(base + "/victim/s" + i.toString())) {
                return false
            }
        }
        return true
    }

    /*
     * copy("<symlink>/", to:<absent>): the trailing slash must not make the
     * copy resolve through the link; the link itself is copied as a link and
     * the tree it points to is neither read into the destination nor modified.
     */
    @TestCase
    func testCopySymlinkTrailingSlashCopiesLinkOnly(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_cp_slash"
        removeIfExists(base, recursive: true)
        makeVictim(base, 3)
        SymbolicLink.create(base + "/link", to: base + "/victim")

        copy(base + "/link/", to: base + "/copied")

        // exists() resolves through links, so classify with no-follow lstat
        // semantics: "copied" must be a link, never a real directory holding
        // the victim's files.
        @Expect(exists(base + "/copied"))
        @Expect(!FileInfo(base + "/copied").isDirectory())
        @Expect(sentinelsAlive(base, 3))
        // The copy must be a link to the same target, not a directory.
        let info = FileInfo(base + "/copied")
        @Expect(info.isSymbolicLink())
        removeIfExists(base, recursive: true)
    }

    /*
     * copy("<symlink>/.", to:<absent>): same guarantee for a trailing '/.'.
     */
    @TestCase
    func testCopySymlinkTrailingDotCopiesLinkOnly(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_cp_dot"
        removeIfExists(base, recursive: true)
        makeVictim(base, 3)
        SymbolicLink.create(base + "/link", to: base + "/victim")

        copy(base + "/link/.", to: base + "/copied")

        @Expect(exists(base + "/copied"))
        @Expect(!FileInfo(base + "/copied").isDirectory())
        @Expect(sentinelsAlive(base, 3))
        let info = FileInfo(base + "/copied")
        @Expect(info.isSymbolicLink())
        removeIfExists(base, recursive: true)
    }

    /*
     * copy("<dir>/", to:<absent>): a trailing slash on a real directory keeps
     * the normal recursive copy behavior (normalization must not break
     * legitimate trailing-slash usage).
     */
    @TestCase
    func testCopyDirTrailingSlashDeepCopies(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_cp_dir"
        removeIfExists(base, recursive: true)
        Directory.create(base + "/tree/sub", recursive: true)
        touch(base + "/tree/f.txt")
        touch(base + "/tree/sub/g.txt")

        copy(base + "/tree/", to: base + "/out")

        @Expect(exists(base + "/out/f.txt"))
        @Expect(exists(base + "/out/sub/g.txt"))
        @Expect(exists(base + "/tree/f.txt"))
        removeIfExists(base, recursive: true)
    }

    /*
     * copy(<dir>, to:"<symlink>/", overwrite:true): a suffixed symlink
     * destination must not resolve through the link either. Overwriting a
     * link with a directory is a type mismatch and is rejected: the link
     * stays a link and the tree it points to receives no new content.
     */
    @TestCase
    func testCopyDirToSymlinkTrailingSlashDoesNotWriteThroughLink(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_cp_dst"
        removeIfExists(base, recursive: true)
        makeVictim(base, 3)
        Directory.create(base + "/srcdir", recursive: true)
        touch(base + "/srcdir/f.txt")
        SymbolicLink.create(base + "/link", to: base + "/victim")

        var threw = false
        try {
            copy(base + "/srcdir", to: base + "/link/", overwrite: true)
        } catch (_: FSException) {
            threw = true
        }

        @Expect(threw)
        @Expect(exists(base + "/srcdir/f.txt"))
        @Expect(!exists(base + "/victim/f.txt"))
        @Expect(FileInfo(base + "/link").isSymbolicLink())
        @Expect(sentinelsAlive(base, 3))
        removeIfExists(base, recursive: true)
    }

    /*
     * copy("<file>/", to:<absent>): a trailing slash on a regular file also
     * behaves like the unsuffixed spelling (the file is copied); previously
     * this spelling failed with a spurious error from the suffix.
     */
    @TestCase
    func testCopyFileTrailingSlashCopiesFile(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_cp_file"
        removeIfExists(base, recursive: true)
        Directory.create(base, recursive: true)
        File.writeTo(base + "/f.txt", [67, 74])

        copy(base + "/f.txt/", to: base + "/out.txt")

        @Expect(exists(base + "/out.txt"))
        @Expect(File.readFrom(base + "/out.txt").size == 2)
        removeIfExists(base, recursive: true)
    }
}

/*
 * Coverage note (parent finding of issue #1499 comment 176): the suffixed
 * copy("link/", to:) variant dereferences the link through the POSIX
 * trailing-slash lstat semantics. It is fully deterministic and pinned down
 * by the cases above; the same root cause in remove/rename is covered by
 * test_fs_remove_rename_symlink_security.cj.
 */
