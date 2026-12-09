/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: meg_gnu_l1_text.gz, meg_gnu_l5_text.gz, meg_gnu_l6_lcg.gz, meg_gnu_l9_text.gz, meg_gnu_noname_text.gz, meg_gnu_rsync_text.gz, meg_net_df_fastest_lcg.deflate, meg_net_df_opt_lcg.deflate, meg_net_gz_fastest_text.gz, meg_net_gz_none_text.gz, meg_net_gz_opt_text.gz
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.fs.*
import std.io.*
import stdx.compress.zlib.*
import std.unittest.*
import std.unittest.testmacro.*

let TEXTLINE: Array<UInt8> = "The quick brown fox jumps over the lazy dog 0123456789\n".toArray()

func payloadText(): Array<UInt8> {
    let out = Array<UInt8>(TEXTLINE.size * 1200, repeat: 0)
    var off: Int64 = 0
    while (off < out.size) {
        var j: Int64 = 0
        while (j < TEXTLINE.size) { out[off + j] = TEXTLINE[j]; j += 1 }
        off += TEXTLINE.size
    }
    return out
}

func payloadLcg(): Array<UInt8> {
    var x: Int64 = 12345
    let out = Array<UInt8>(65536, repeat: 0)
    var i: Int64 = 0
    while (i < 65536) {
        x = (x * 1103515245 + 12345) % 4294967296
        out[i] = UInt8((x >> 16) & 0xFF)
        i += 1
    }
    return out
}

func decodeFile(path: String, wrap: WrapType): Array<UInt8> {
    let data = File.readFrom(Path(path))
    let d = DecompressInputStream(ByteBuffer(data), wrap: wrap)
    let out = ByteBuffer()
    let b = Array<UInt8>(65536, repeat: 0)
    while (true) {
        let n = d.read(b)
        if (n == 0) { break }
        out.write(b[0..n])
    }
    d.close()
    return readToEnd(out)
}

func check(file: String, isText: Bool, expectLen: Int64, wrap: WrapType): Bool {
    let got = decodeFile(file, wrap)
    if (got.size != expectLen) { return false }
    let want = if (isText) { payloadText() } else { payloadLcg() }
    var i: Int64 = 0
    while (i < want.size) {
        if (want[i] != got[i]) { return false }
        i += 1
    }
    return true
}

@Test
class TestZlibMultiEncoderDecode {
    @TestCase
    func gnuGzipLevelsDecode(): Unit {
        @Assert(check("meg_gnu_l1_text.gz", true, 66000, GzipFormat))
        @Assert(check("meg_gnu_l5_text.gz", true, 66000, GzipFormat))
        @Assert(check("meg_gnu_l9_text.gz", true, 66000, GzipFormat))
        @Assert(check("meg_gnu_l6_lcg.gz", false, 65536, GzipFormat))
    }

    @TestCase
    func gnuGzipHeaderVariantsDecode(): Unit {
        @Assert(check("meg_gnu_rsync_text.gz", true, 66000, GzipFormat))
        @Assert(check("meg_gnu_noname_text.gz", true, 66000, GzipFormat))
    }

    @TestCase
    func dotNetGzipDecode(): Unit {
        @Assert(check("meg_net_gz_fastest_text.gz", true, 66000, GzipFormat))
        @Assert(check("meg_net_gz_opt_text.gz", true, 66000, GzipFormat))
        @Assert(check("meg_net_gz_none_text.gz", true, 66000, GzipFormat))
    }

    @TestCase
    func dotNetDeflateDecode(): Unit {
        @Assert(check("meg_net_df_fastest_lcg.deflate", false, 65536, DeflateFormat))
        @Assert(check("meg_net_df_opt_lcg.deflate", false, 65536, DeflateFormat))
    }
}
