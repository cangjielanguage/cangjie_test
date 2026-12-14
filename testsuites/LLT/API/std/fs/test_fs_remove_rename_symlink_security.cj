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
 * Security regression test for issue 1499 (CWE-59/CWE-367, symlink swap /
 * trailing-slash escape in CJ_FS_Remove and CJ_FS_Rename).
 *
 * POSIX resolves a trailing slash as an appended '.', so lstat("link/") follows
 * the link and the final component is no longer handled as the link itself.
 * Before the fix, remove("<symlink>/", recursive:true) and
 * rename(..., to:"<symlink>/", overwrite:true) destroyed the whole tree the
 * link pointed to; the recursive delete also followed symlinks swapped into
 * place between the check and the use (TOCTOU). After the fix, remove/rename
 * never follow symlinks for the final component (a trailing '/' or '/.' does
 * not change this). rename(overwrite:true) keeps the documented overwrite
 * behavior: the target entry is removed with the same fd-anchored, no-follow
 * recursive removal used by remove (only after the kernel reports the target
 * occupied by a directory), and then the rename is retried.
 */
@Test
class FsRemoveRenameSymlinkSecurityTest {
    func touch(p: String): Unit {
        let f = File(p, OpenMode.Write)
        f.close()
    }

    func makeVictim(base: String, count: Int64): Unit {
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
     * remove(symlink, recursive:true) removes only the link itself.
     */
    @TestCase
    func testRemoveSymlinkRecursiveRemovesLinkOnly(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rm_sym"
        removeIfExists(base, recursive: true)
        makeVictim(base, 3)
        SymbolicLink.create(base + "/link", to: base + "/victim")

        remove(base + "/link", recursive: true)

        @Expect(!exists(base + "/link"))
        @Expect(exists(base + "/victim"))
        @Expect(sentinelsAlive(base, 3))
        removeIfExists(base, recursive: true)
    }

    /*
     * remove("<symlink>/", recursive:true): the trailing slash must not make
     * the removal follow the link and destroy its target.
     */
    @TestCase
    func testRemoveSymlinkTrailingSlashRemovesLinkOnly(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rm_slash"
        removeIfExists(base, recursive: true)
        makeVictim(base, 3)
        SymbolicLink.create(base + "/link", to: base + "/victim")

        remove(base + "/link/", recursive: true)

        @Expect(!exists(base + "/link"))
        @Expect(exists(base + "/victim"))
        @Expect(sentinelsAlive(base, 3))
        removeIfExists(base, recursive: true)
    }

    /*
     * remove("<symlink>/.", recursive:true): same guarantee for a trailing '/.'.
     */
    @TestCase
    func testRemoveSymlinkTrailingDotRemovesLinkOnly(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rm_dot"
        removeIfExists(base, recursive: true)
        makeVictim(base, 3)
        SymbolicLink.create(base + "/link", to: base + "/victim")

        remove(base + "/link/.", recursive: true)

        @Expect(!exists(base + "/link"))
        @Expect(exists(base + "/victim"))
        @Expect(sentinelsAlive(base, 3))
        removeIfExists(base, recursive: true)
    }

    /*
     * remove("<dir>/", recursive:true): a trailing slash on a real directory
     * still removes the directory recursively (normalization must not break
     * legitimate trailing-slash usage).
     */
    @TestCase
    func testRemoveDirTrailingSlashRecursivelyDeletes(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rm_dir"
        removeIfExists(base, recursive: true)
        Directory.create(base + "/tree/sub", recursive: true)
        touch(base + "/tree/f.txt")
        touch(base + "/tree/sub/g.txt")

        remove(base + "/tree/", recursive: true)

        @Expect(!exists(base + "/tree"))
        removeIfExists(base, recursive: true)
    }

    /*
     * remove("<symlink>/", recursive:false): the non-recursive branch also
     * removes the link itself, consistent with remove("<symlink>").
     */
    @TestCase
    func testRemoveSymlinkTrailingSlashNonRecursiveRemovesLink(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rm_norec"
        removeIfExists(base, recursive: true)
        makeVictim(base, 3)
        SymbolicLink.create(base + "/link", to: base + "/victim")

        remove(base + "/link/", recursive: false)

        @Expect(!exists(base + "/link"))
        @Expect(exists(base + "/victim"))
        @Expect(sentinelsAlive(base, 3))
        removeIfExists(base, recursive: true)
    }

    /*
     * A symlink inside a recursively removed tree is removed as the link
     * itself; the tree it points to outside is untouched.
     */
    @TestCase
    func testRemoveTreeWithSymlinkInsideDoesNotFollow(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rm_inside"
        removeIfExists(base, recursive: true)
        makeVictim(base, 3)
        Directory.create(base + "/tree", recursive: true)
        SymbolicLink.create(base + "/tree/link", to: base + "/victim")
        touch(base + "/tree/f.txt")

        remove(base + "/tree", recursive: true)

        @Expect(!exists(base + "/tree"))
        @Expect(exists(base + "/victim"))
        @Expect(sentinelsAlive(base, 3))
        removeIfExists(base, recursive: true)
    }

    /*
     * remove(".", recursive:true) must fail instead of deleting the contents
     * of the current working directory.
     */
    @TestCase
    func testRemoveDotRecursiveIsRejected(): Unit {
        var threw = false
        try {
            remove(".", recursive: true)
        } catch (_: FSException) {
            threw = true
        }
        @Expect(threw)
    }

    /*
     * Removing a path that does not exist still reports an error (existing
     * behavior must not regress into a silent no-op).
     */
    @TestCase
    func testRemoveNonExistentPathStillThrows(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rm_absent"
        removeIfExists(base, recursive: true)
        var threw = false
        try {
            remove(base + "/no_such_path", recursive: true)
        } catch (_: FSException) {
            threw = true
        }
        @Expect(threw)
        removeIfExists(base, recursive: true)
    }

    /*
     * The FSException raised for a missing path still carries the OS error
     * description in its message (guards the native strerror_r usage: an
     * accidental switch to the GNU variant would silently blank the text).
     */
    @TestCase
    func testRemoveNonExistentPathMessageDescribesOsError(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rm_msg"
        removeIfExists(base, recursive: true)
        var msg = ""
        try {
            remove(base + "/no_such_path", recursive: true)
        } catch (e: FSException) {
            msg = e.message
        }
        @Expect(msg.contains("No such file or directory"))
        removeIfExists(base, recursive: true)
    }

    /*
     * rename(file, to:"<symlink>/", overwrite:true): atomically replaces the
     * link itself; the tree the link pointed to is untouched.
     */
    @TestCase
    func testRenameFileToSymlinkTrailingSlashReplacesLinkOnly(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rn_slash"
        removeIfExists(base, recursive: true)
        makeVictim(base, 3)
        touch(base + "/src.txt")
        SymbolicLink.create(base + "/link", to: base + "/victim")

        rename(base + "/src.txt", to: base + "/link/", overwrite: true)

        @Expect(!exists(base + "/src.txt"))
        @Expect(exists(base + "/link"))
        // The entry at "link" is now a plain file: path resolution through it
        // must no longer reach the victim directory.
        @Expect(!exists(base + "/link/s0"))
        @Expect(sentinelsAlive(base, 3))
        removeIfExists(base, recursive: true)
    }

    /*
     * rename(file, to:"<symlink>", overwrite:true): same guarantee without the
     * trailing slash; the link itself is replaced, its target is untouched.
     */
    @TestCase
    func testRenameFileToSymlinkReplacesLinkOnly(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rn_sym"
        removeIfExists(base, recursive: true)
        makeVictim(base, 3)
        touch(base + "/src.txt")
        SymbolicLink.create(base + "/link", to: base + "/victim")

        rename(base + "/src.txt", to: base + "/link", overwrite: true)

        @Expect(!exists(base + "/src.txt"))
        @Expect(exists(base + "/link"))
        @Expect(!exists(base + "/link/s0"))
        @Expect(sentinelsAlive(base, 3))
        removeIfExists(base, recursive: true)
    }

    /*
     * rename(dir, to:<empty dir>, overwrite:true): the empty directory target
     * is replaced by the source directory.
     */
    @TestCase
    func testRenameDirToEmptyDirReplacesTarget(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rn_empty"
        removeIfExists(base, recursive: true)
        Directory.create(base + "/srcdir", recursive: true)
        touch(base + "/srcdir/f.txt")
        Directory.create(base + "/emptydst", recursive: true)

        rename(base + "/srcdir", to: base + "/emptydst", overwrite: true)

        @Expect(!exists(base + "/srcdir"))
        @Expect(exists(base + "/emptydst/f.txt"))
        removeIfExists(base, recursive: true)
    }

    /*
     * rename(dir, to:<non-empty dir>, overwrite:true): the target directory is
     * removed (recursively, without following symlinks) and replaced by the
     * source directory — the documented overwrite behavior is kept.
     */
    @TestCase
    func testRenameDirToNonEmptyDirReplacesTarget(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rn_full"
        removeIfExists(base, recursive: true)
        Directory.create(base + "/srcdir", recursive: true)
        touch(base + "/srcdir/f.txt")
        Directory.create(base + "/dst", recursive: true)
        touch(base + "/dst/keep.txt")

        rename(base + "/srcdir", to: base + "/dst", overwrite: true)

        @Expect(!exists(base + "/srcdir"))
        @Expect(exists(base + "/dst/f.txt"))
        @Expect(!exists(base + "/dst/keep.txt"))
        removeIfExists(base, recursive: true)
    }

    /*
     * rename(file, to:<existing target>, overwrite:false): rejected when the
     * target exists, for both plain files and symlinks.
     */
    @TestCase
    func testRenameNoOverwriteRejectsExistingTarget(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rn_noov"
        removeIfExists(base, recursive: true)
        makeVictim(base, 3)
        touch(base + "/src.txt")
        touch(base + "/dst.txt")
        SymbolicLink.create(base + "/link", to: base + "/victim")

        var threwFile = false
        try {
            rename(base + "/src.txt", to: base + "/dst.txt", overwrite: false)
        } catch (_: FSException) {
            threwFile = true
        }
        @Expect(threwFile)
        @Expect(exists(base + "/dst.txt"))

        var threwLink = false
        try {
            rename(base + "/src.txt", to: base + "/link", overwrite: false)
        } catch (_: FSException) {
            threwLink = true
        }
        @Expect(threwLink)
        @Expect(exists(base + "/src.txt"))
        @Expect(sentinelsAlive(base, 3))
        removeIfExists(base, recursive: true)
    }

    /*
     * rename(file, to:"<existing file>/" or "<existing file>/.", overwrite:false):
     * the overwrite guard checks the suffix-stripped spelling of the target,
     * so a suffixed spelling of an existing file cannot slip past the guard
     * (raw lstat("file/") returns ENOTDIR, i.e. "not exists") and be silently
     * replaced. Both the file and the link variants must be rejected while
     * the target stays intact; a trailing slash on a *non-existing* target
     * keeps the plain-rename success.
     */
    @TestCase
    func testRenameNoOverwriteSuffixedTargetIsRejected(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rn_slashov"
        removeIfExists(base, recursive: true)
        makeVictim(base, 3)
        touch(base + "/src.txt")
        touch(base + "/dst.txt")
        SymbolicLink.create(base + "/link", to: base + "/victim")

        var threwSlash = false
        try {
            rename(base + "/src.txt", to: base + "/dst.txt/", overwrite: false)
        } catch (_: FSException) {
            threwSlash = true
        }
        @Expect(threwSlash)
        @Expect(exists(base + "/src.txt"))
        @Expect(exists(base + "/dst.txt"))

        var threwDot = false
        try {
            rename(base + "/src.txt", to: base + "/dst.txt/.", overwrite: false)
        } catch (_: FSException) {
            threwDot = true
        }
        @Expect(threwDot)
        @Expect(exists(base + "/dst.txt"))

        var threwPath = false
        try {
            rename(Path(base + "/src.txt"), to: Path(base + "/dst.txt/"), overwrite: false)
        } catch (_: FSException) {
            threwPath = true
        }
        @Expect(threwPath)
        @Expect(exists(base + "/src.txt"))

        var threwLink = false
        try {
            rename(base + "/src.txt", to: base + "/link/", overwrite: false)
        } catch (_: FSException) {
            threwLink = true
        }
        @Expect(threwLink)
        @Expect(exists(base + "/src.txt"))
        @Expect(exists(base + "/link"))
        @Expect(sentinelsAlive(base, 3))

        rename(base + "/src.txt", to: base + "/fresh/", overwrite: false)
        @Expect(!exists(base + "/src.txt"))
        @Expect(exists(base + "/fresh"))
        removeIfExists(base, recursive: true)
    }

    /*
     * remove("<symlink>/.", recursive:false): the non-recursive branch also
     * strips the trailing '/.' and removes the link itself.
     */
    @TestCase
    func testRemoveSymlinkTrailingDotNonRecursiveRemovesLink(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rm_dotnr"
        removeIfExists(base, recursive: true)
        makeVictim(base, 3)
        SymbolicLink.create(base + "/link", to: base + "/victim")

        remove(base + "/link/.", recursive: false)

        @Expect(!exists(base + "/link"))
        @Expect(exists(base + "/victim"))
        @Expect(sentinelsAlive(base, 3))
        removeIfExists(base, recursive: true)
    }

    /*
     * rename("<symlink>/", to:<plain name>, overwrite:false): the source-side
     * trailing slash also affects only the link itself: the link entry is
     * renamed away and the tree it pointed to is untouched.
     */
    @TestCase
    func testRenameSymlinkTrailingSlashSourceMovesLinkOnly(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rn_src"
        removeIfExists(base, recursive: true)
        makeVictim(base, 3)
        SymbolicLink.create(base + "/link", to: base + "/victim")

        rename(base + "/link/", to: base + "/moved")

        @Expect(!exists(base + "/link"))
        @Expect(exists(base + "/moved"))
        @Expect(exists(base + "/victim"))
        @Expect(sentinelsAlive(base, 3))
        removeIfExists(base, recursive: true)
    }

    /*
     * Compatibility guard (compatibility-gate follow-up): removing a regular
     * file with recursive: true from a parent directory that is writable and
     * searchable but not readable must keep succeeding. Plain unlink only
     * needs write+search permission on the parent, and the fd-anchored
     * recursive machinery must not add a parent read requirement for entries
     * it can remove by name (Go os.RemoveAll behaves the same way).
     */
    @TestCase
    func testRemoveFileFromUnreadableParentDirRecursive(): Unit {
        let base = canonicalize(Path("./")).toString() + "/cj_1499_rm_perm"
        removeIfExists(base, recursive: true)
        Directory.create(base + "/parent", recursive: true)
        File.writeTo(base + "/parent/f.txt", [65])

        @Expect(FileInfo(base + "/parent").setReadable(false))

        var threw = false
        try {
            remove(base + "/parent/f.txt", recursive: true)
        } catch (_: FSException) {
            threw = true
        }

        @Expect(!threw)
        @Expect(!exists(base + "/parent/f.txt"))
        // Restore readability before cleaning up the directories recursively:
        // walking a directory tree does require read access to the parent.
        @Expect(FileInfo(base + "/parent").setReadable(true))
        removeIfExists(base, recursive: true)
        @Expect(!exists(base))
    }
}

/*
 * Coverage note (issue #1499 scenario A): the TOCTOU window where a queued
 * directory is swapped for a symlink during a recursive remove is a race
 * window that a deterministic LLT cannot occupy reliably. It was verified
 * with an out-of-tree 100-iteration racing probe; the fix removes the window
 * structurally (openat/fdopendir/unlinkat with O_NOFOLLOW), so the cases
 * above pin down the deterministic behavior that makes the exploit
 * impossible.
 */
