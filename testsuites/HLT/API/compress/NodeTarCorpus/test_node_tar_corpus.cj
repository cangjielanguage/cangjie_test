/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: bad-cksum.tar, body-byte-counts.tar, dir.tar, emptypax.tar, file.tar, global-header.tar, links.tar, links-invalid.tar, links-strip.tar, long-paths.tar, long-pax.tar, next-file-has-long.tar, null-byte.tar, path-missing.tar, trailing-slash-corner-case.tar, utf8.tar
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.fs.*
import std.io.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
 class TestNodeTarCorpus {

    func parseKind(path: String): String {
        var kind = "OK"
        try {
            var count: Int64 = 0
            for (e in TarReader(File(path, Read)).iterator()) {
                count += 1
                if (let Some(s) <- e.stream) {
                    let b = Array<UInt8>(4096, repeat: 0)
                    while (true) {
                        let n = s.read(b)
                        if (n == 0) { break }
                    }
                }
            }
            return "OK|" + count.toString()
        } catch (e: TarException) {
            return "TAREX"
        } catch (e: Exception) {
            return "OTHER: " + e.message
        }
    }

    @TestCase
    func nbad_cksum(): Unit {
        @Assert(parseKind("bad-cksum.tar"), "TAREX")
    }

    @TestCase
    func nbody_byte_counts(): Unit {
        @Assert(parseKind("body-byte-counts.tar"), "OK|4")
    }

    @TestCase
    func ndir(): Unit {
        @Assert(parseKind("dir.tar"), "OK|1")
    }

    @TestCase
    func nemptypax(): Unit {
        @Assert(parseKind("emptypax.tar"), "OK|2")
    }

    @TestCase
    func nfile(): Unit {
        @Assert(parseKind("file.tar"), "OK|1")
    }

    @TestCase
    func nglobal_header(): Unit {
        @Assert(parseKind("global-header.tar"), "OK|1")
    }

    @TestCase
    func nlinks_invalid(): Unit {
        @Assert(parseKind("links-invalid.tar"), "OK|3")
    }

    @TestCase
    func nlinks_strip(): Unit {
        @Assert(parseKind("links-strip.tar"), "OK|5")
    }

    @TestCase
    func nlinks(): Unit {
        @Assert(parseKind("links.tar"), "OK|3")
    }

    @TestCase
    func nlong_paths(): Unit {
        @Assert(parseKind("long-paths.tar"), "OK|32")
    }

    @TestCase
    func nlong_pax(): Unit {
        @Assert(parseKind("long-pax.tar"), "OK|1")
    }

    @TestCase
    func nnext_file_has_long(): Unit {
        @Assert(parseKind("next-file-has-long.tar"), "OK|2")
    }

    @TestCase
    func nnull_byte(): Unit {
        @Assert(parseKind("null-byte.tar"), "OK|2")
    }

    @TestCase
    func npath_missing(): Unit {
        @Assert(parseKind("path-missing.tar"), "OK|1")
    }

    @TestCase
    func ntrailing_slash_corner_case(): Unit {
        @Assert(parseKind("trailing-slash-corner-case.tar"), "OK|3")
    }

    @TestCase
    func nutf8(): Unit {
        @Assert(parseKind("utf8.tar"), "OK|3")
    }
}
