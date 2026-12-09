/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.fs.*
import std.io.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

func writeGnuArchive(): Array<UInt8> {
    let buf = ByteBuffer()
    let w = TarWriter(buf, TarEntryFormat.Gnu)
    let e = GnuTarEntry(Path("w_src.txt"))
    w.write(e)
    w.finish()
    return readToEnd(buf)
}

@Test
class TestTarGnuPrefixField {
    @TestCase
    func gnuPrefixFieldAllZeroAfterWrite(): Unit {
        let arr = writeGnuArchive()
        var nonZero: Int64 = 0
        var i: Int64 = 345
        while (i < 500) {
            if (arr[i] != 0) { nonZero += 1; i = 500 } else { i += 1 }
        }
        @Assert(nonZero, 0)
    }

    @TestCase
    func gnuArchiveSelfReadable(): Unit {
        let arr = writeGnuArchive()
        var count: Int64 = 0
        for (e in TarReader(ByteBuffer(arr)).iterator()) {
            count += 1
            if (let Some(s) <- e.stream) {
                let b = Array<UInt8>(4096, repeat: 0)
                while (true) {
                    let n = s.read(b)
                    if (n == 0) { break }
                }
            }
        }
        @Assert(count, 1)
    }
}
