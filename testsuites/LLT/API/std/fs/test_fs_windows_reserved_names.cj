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

/*
 * Test description: Guard the consistency between the judgment family
 * (exists / FileInfo / canonicalize / File.create guard) and the open family
 * (CreateFile-based) for Windows reserved device names (CON, NUL, COM1, ...).
 *
 * Related: Cangjie/cangjie_runtime issue #1262, PR #2101.
 *
 * Notes:
 * - Recent Windows versions allow creating real files named with reserved
 *   device names, while GetFileAttributesExW-based probes fail on such paths.
 *   Real-file branches are asserted only when the platform actually
 *   materialized a real file (detected via FileInfo), which keeps this test
 *   version-independent: on older Windows the name resolves to a device and
 *   no file is created, so those branches are skipped.
 * - "NUL" never materializes as a filesystem entry; only the agreement
 *   between exists() and FileInfo is asserted there, never a specific value.
 */
func probeFileInfoSize(path: String): Option<Int64> {
    try {
        return Some(FileInfo(path).size)
    } catch (_) {
        return None
    }
}

// Confirms a REAL file with the expected content size exists. The size match
// is essential: after the attribute-probe fix, FileInfo also succeeds for
// device names (size 0), and opening a reserved name for reading when it
// resolves to a device (e.g. the console) would block forever.
func probeIsRealFile(path: String, expectedSize: Int64): Bool {
    try {
        return FileInfo(path).size == expectedSize
    } catch (_) {
        return false
    }
}

func probeCanonicalizeOk(path: String): Bool {
    try {
        canonicalize(path)
        return true
    } catch (_) {
        return false
    }
}

func probeCreateThrows(path: String): Bool {
    try {
        let file = File.create(path)
        file.close()
        return false
    } catch (e: FSException) {
        return true
    } catch (_) {
        return false
    }
}

func optionIsSome<T>(opt: Option<T>): Bool {
    match (opt) {
        case Some(_) => true
        case None => false
    }
}

@Test
class FsWindowsReservedNameTest {
    let workDir = "./cj_fs_reserved_name_guard"

    @BeforeEach
    func setUp(): Unit {
        removeIfExists(workDir, recursive: true)
        Directory.create(workDir, recursive: true)
    }

    @AfterAll
    func tearDownAll(): Unit {
        removeIfExists(workDir, recursive: true)
    }

    /*
     * Test description: When a real file named with a reserved device name
     * exists, the judgment family must acknowledge it, the data must be
     * readable back, and File.create must refuse to overwrite it.
     * Test API: exists / FileInfo / canonicalize / File.readFrom / File.create
     */
    @TestCase
    func testReservedNameRealFileFamilyAgreement(): Unit {
        let conPath = workDir + "/CON"
        let payload: Array<Byte> = [1, 2, 3]
        try {
            File.writeTo(conPath, payload)
        } catch (_) {
        }

        // Enter the assertions only when a real file carrying our payload was
        // materialized (size matches). Never open a reserved-name path for
        // reading unless the real file is confirmed, otherwise the path may
        // resolve to a device (console) and block forever.
        if (probeIsRealFile(conPath, 3)) {
            @Expect(exists(conPath), true)
            let readBack = File.readFrom(conPath)
            @Expect(readBack == payload, true)
            @Expect(probeCanonicalizeOk(conPath), true)
            // Documented contract: creating an existing file throws FSException
            @Expect(probeCreateThrows(conPath), true)
        } else {
            // The name resolved to a device (older Windows) or creation was
            // rejected: no real file was materialized. Only the family
            // agreement between exists() and FileInfo is guaranteed here,
            // never a specific value (depends on the Windows version).
            @Expect(optionIsSome(probeFileInfoSize(conPath)), exists(conPath))
        }
    }

    /*
     * Test description: "NUL" has no real filesystem entry on any Windows
     * version. exists() and FileInfo must agree with each other regardless
     * of how the platform resolves the device name.
     * Test API: exists / FileInfo
     */
    @TestCase
    func testNulDeviceFamilyAgreement(): Unit {
        let nulPath = workDir + "/NUL"
        let ex = exists(nulPath)
        let infoOpt = probeFileInfoSize(nulPath)
        @Expect(optionIsSome(infoOpt), ex)
    }

    /*
     * Test description: Baseline for a regular (non-reserved) file name: the
     * whole judgment family must acknowledge it on every Windows version.
     * Test API: File.writeTo / exists / FileInfo / canonicalize / File.create
     */
    @TestCase
    func testRegularFileFamilyBaseline(): Unit {
        let path = workDir + "/regular_guard.txt"
        File.writeTo(path, [7, 7, 7])
        @Expect(exists(path), true)
        let sizeOpt = probeFileInfoSize(path)
        @Expect(optionIsSome(sizeOpt), true)
        if (let Some(size) <- sizeOpt) {
            @Expect(size, 3)
        }
        @Expect(probeCanonicalizeOk(path), true)
        @Expect(probeCreateThrows(path), true)
    }
}
