/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// (Windows)EXEC:  %compiler %cmp_opt %f -o %output %cmp_utest_opt
// (Windows)EXEC-PIPE: %run %run_opt %output %run_utest_opt %run_args

internal import std.fs.*

// Returns the absolute form of the path (via canonicalize), or None when
// canonicalization fails. Note: canonicalize returns a plain Win32 absolute
// path without the extended-length prefix; callers that need the "\\?\"
// form prepend the prefix themselves.
func probeCanonicalizeDir(path: String): Option<String> {
    try {
        return Some(canonicalize(path).toString())
    } catch (_) {
        return None
    }
}

// Manually builds the extended-length ("\\?\"-prefixed) form of an absolute
// path. The separators after the prefix must be backslashes, matching the
// canonicalize output on Windows.
func probeExtLengthPath(absPath: String): String {
    return "\\\\?\\" + absPath
}

/*
 * Test description: Guard the FindFirstFileW fallback inside the Windows
 * attribute query (GetFileAttributesExW -> FindFirstFileW, used for reserved
 * device names):
 * 1. DOS meta-characters '<' (DOS_STAR), '>' (DOS_QM) and '"' (DOS_DOT) must
 *    be rejected like '*' and '?', so exists()/FileInfo cannot be abused as
 *    a blind oracle probing restricted directory entries by name prefix.
 * 2. The "\\?\" extended-length prefix (built manually over the absolute
 *    path returned by canonicalize) must not be rejected by the '?' inside
 *    the prefix itself; the fallback must stay reachable for extended-length
 *    paths, including beyond-MAX_PATH ones.
 * 3. A fallback hit must be the exact entry named by the path (case-
 *    insensitive Win32 semantics), never a pattern or short-name match for
 *    a different entry.
 *
 * Related: Cangjie/cangjie_runtime issue #1625 (SEC-169, CWE-155).
 */
@Test
class FsWindowsFindFallbackWildcardTest {
    let workDir = "./cj_fs_find_fallback_guard"

    @BeforeEach
    func setUp(): Unit {
        removeIfExists(workDir, recursive: true)
        Directory.create(workDir, recursive: true)
        File.writeTo(workDir + "/alpha_probe.txt", [1, 2, 3])
    }

    @AfterAll
    func tearDownAll(): Unit {
        removeIfExists(workDir, recursive: true)
    }

    /*
     * Test description: DOS meta-characters must never widen an exact-path
     * probe into a directory scan, even when a matching real entry exists
     * in the probed directory. Before the fix, "a<" matched the real
     * "alpha_probe.txt" via FindFirstFileW and was reported as existing.
     * Test API: exists
     */
    @TestCase
    func testDosMetaCharactersDoNotActAsOracle(): Unit {
        @Expect(exists(workDir + "/a<"), false)
        @Expect(exists(workDir + "/a>"), false)
        @Expect(exists(workDir + "/a\""), false)
        // The real entry itself stays reachable via its exact name.
        @Expect(exists(workDir + "/alpha_probe.txt"), true)
    }

    /*
     * Test description: Classic wildcards keep being rejected (regression
     * guard for the pre-existing '*'/'?' filter).
     * Test API: exists
     */
    @TestCase
    func testClassicWildcardsStayRejected(): Unit {
        @Expect(exists(workDir + "/alpha_probe.tx*"), false)
        @Expect(exists(workDir + "/alpha_probe.tx?"), false)
        @Expect(exists(workDir + "/*"), false)
        @Expect(exists(workDir + "/?"), false)
    }

    /*
     * Test description: The "\\?\" extended-length prefix must not be
     * rejected by the '?' at its 3rd character: existing entries under the
     * prefix are acknowledged, nonexistent entries stay absent, and DOS
     * meta-characters after the prefix are still denied.
     * Test API: canonicalize / exists
     */
    @TestCase
    func testExtendedLengthPrefixStaysReachable(): Unit {
        let absDirOpt = probeCanonicalizeDir(workDir)
        if (let Some(absDir) <- absDirOpt) {
            // Build the extended-length form manually (canonicalize returns a
            // plain absolute path) and guard the prefix shape.
            let extDir = probeExtLengthPath(absDir)
            @Expect(extDir.startsWith("\\\\?\\"), true)
            @Expect(exists(extDir + "\\alpha_probe.txt"), true)
            @Expect(exists(extDir + "\\no_such_entry.txt"), false)
            @Expect(exists(extDir + "\\a<"), false)
            @Expect(exists(extDir + "\\alpha_probe.tx*"), false)
        } else {
            // canonicalize must not fail for an existing directory.
            @Expect(absDirOpt.isSome(), true)
        }
    }

    /*
     * Test description: When a real reserved-name file is materialized
     * (recent Windows versions allow it), the fallback must keep
     * acknowledging it, including the case-insensitive variant and the
     * "\\?\" extended-length form; nothing may be widened into a pattern
     * match either.
     * Test API: File.writeTo / FileInfo / canonicalize / exists
     */
    @TestCase
    func testReservedNameFallbackUnbroken(): Unit {
        let conPath = workDir + "/CON"
        try {
            File.writeTo(conPath, [9, 9])
        } catch (_) {
        }
        // Enter only when a real file (size 2) actually materialized; on
        // older Windows the name resolves to a device and nothing is
        // materialized, so the platform-specific branches are skipped.
        let materialized = try {
            FileInfo(conPath).size == 2
        } catch (_) {
            false
        }
        if (!materialized) {
            return
        }
        @Expect(exists(conPath), true)
        @Expect(exists(workDir + "/con"), true)
        let absDirOpt = probeCanonicalizeDir(workDir)
        if (let Some(absDir) <- absDirOpt) {
            let extDir = probeExtLengthPath(absDir)
            @Expect(exists(extDir + "\\CON"), true)
            @Expect(exists(extDir + "\\CO<"), false)
        }
    }
}
