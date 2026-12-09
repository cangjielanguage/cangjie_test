/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: enc_df_empty.deflate, enc_df_l0_text.deflate, enc_df_l1_text.deflate, enc_df_l2_text.deflate, enc_df_l3_text.deflate, enc_df_l4_text.deflate, enc_df_l5_text.deflate, enc_df_l6_text.deflate, enc_df_l7_text.deflate, enc_df_l8_text.deflate, enc_df_l9_text.deflate, enc_df_st0_zeros.deflate, enc_df_st1_zeros.deflate, enc_df_st2_zeros.deflate, enc_df_st3_zeros.deflate, enc_df_st4_zeros.deflate, enc_df_wbm10_mixed.deflate, enc_df_wbm11_mixed.deflate, enc_df_wbm12_mixed.deflate, enc_df_wbm13_mixed.deflate, enc_df_wbm14_mixed.deflate, enc_df_wbm9_mixed.deflate, enc_gz_empty_l0.gz, enc_gz_empty_l9.gz, enc_gz_l0_text.gz, enc_gz_l1_text.gz, enc_gz_l2_text.gz, enc_gz_l3_text.gz, enc_gz_l4_text.gz, enc_gz_l5_text.gz, enc_gz_l6_text.gz, enc_gz_l7_text.gz, enc_gz_l8_text.gz, enc_gz_l9_text.gz, enc_gz_ml1_text.gz, enc_gz_ml2_text.gz, enc_gz_ml3_text.gz, enc_gz_ml4_text.gz, enc_gz_ml5_text.gz, enc_gz_ml6_text.gz, enc_gz_ml7_text.gz, enc_gz_ml8_text.gz, enc_gz_ml9_text.gz, enc_gz_st0_lcg.gz, enc_gz_st1_lcg.gz, enc_gz_st2_lcg.gz, enc_gz_st3_lcg.gz, enc_gz_st4_lcg.gz, enc_gz_wb25_mixed.gz, enc_gz_wb26_mixed.gz, enc_gz_wb27_mixed.gz, enc_gz_wb28_mixed.gz, enc_gz_wb29_mixed.gz, enc_gz_wb30_mixed.gz, enc_gz_wb31_mixed.gz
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

func payloadRamp(): Array<UInt8> {
    return Array<UInt8>(65536, {i => UInt8(i % 256)})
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

func payloadZeros(): Array<UInt8> {
    return Array<UInt8>(65536, repeat: 0)
}

func payloadMixed(): Array<UInt8> {
    let t0 = Array<UInt8>(4096, repeat: 0)
    var j: Int64 = 0
    while (j < 4096) { t0[j] = TEXTLINE[j % TEXTLINE.size]; j += 1 }
    let r0 = Array<UInt8>(4096, {i => UInt8(i % 256)})
    var x: Int64 = 12345
    let l0 = Array<UInt8>(4096, repeat: 0)
    j = 0
    while (j < 4096) {
        x = (x * 1103515245 + 12345) % 4294967296
        l0[j] = UInt8((x >> 16) & 0xFF)
        j += 1
    }
    let z0 = Array<UInt8>(4096, repeat: 0)
    let block = Array<UInt8>(16384, repeat: 0)
    j = 0
    while (j < 16384) {
        if (j < 4096) { block[j] = t0[j] } else if (j < 8192) { block[j] = r0[j - 4096] } else if (j < 12288) { block[j] = l0[j - 8192] } else { block[j] = z0[j - 12288] }
        j += 1
    }
    let out = Array<UInt8>(block.size * 6, repeat: 0)
    var off: Int64 = 0
    while (off < out.size) {
        j = 0
        while (j < block.size) { out[off + j] = block[j]; j += 1 }
        off += block.size
    }
    return out
}

func payload(name: String): Array<UInt8> {
    if (name == "text") { return payloadText() }
    if (name == "ramp") { return payloadRamp() }
    if (name == "lcg") { return payloadLcg() }
    if (name == "zeros") { return payloadZeros() }
    if (name == "mixed") { return payloadMixed() }
    return Array<UInt8>()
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

func checkStream(file: String, pname: String, expectLen: Int64, wrap: WrapType): Bool {
    let got = decodeFile(file, wrap)
    if (got.size != expectLen) { return false }
    let want = payload(pname)
    if (want.size != got.size) { return false }
    var i: Int64 = 0
    while (i < want.size) {
        if (want[i] != got[i]) { return false }
        i += 1
    }
    return true
}

@Test
 class TestZlibEncoderMatrix {

    @TestCase
    func enc_gz_l0_text_gz(): Unit {
        @Assert(checkStream("enc_gz_l0_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_l1_text_gz(): Unit {
        @Assert(checkStream("enc_gz_l1_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_l2_text_gz(): Unit {
        @Assert(checkStream("enc_gz_l2_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_l3_text_gz(): Unit {
        @Assert(checkStream("enc_gz_l3_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_l4_text_gz(): Unit {
        @Assert(checkStream("enc_gz_l4_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_l5_text_gz(): Unit {
        @Assert(checkStream("enc_gz_l5_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_l6_text_gz(): Unit {
        @Assert(checkStream("enc_gz_l6_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_l7_text_gz(): Unit {
        @Assert(checkStream("enc_gz_l7_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_l8_text_gz(): Unit {
        @Assert(checkStream("enc_gz_l8_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_l9_text_gz(): Unit {
        @Assert(checkStream("enc_gz_l9_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_st0_lcg_gz(): Unit {
        @Assert(checkStream("enc_gz_st0_lcg.gz", "lcg", 65536, GzipFormat))
    }

    @TestCase
    func enc_gz_st1_lcg_gz(): Unit {
        @Assert(checkStream("enc_gz_st1_lcg.gz", "lcg", 65536, GzipFormat))
    }

    @TestCase
    func enc_gz_st2_lcg_gz(): Unit {
        @Assert(checkStream("enc_gz_st2_lcg.gz", "lcg", 65536, GzipFormat))
    }

    @TestCase
    func enc_gz_st3_lcg_gz(): Unit {
        @Assert(checkStream("enc_gz_st3_lcg.gz", "lcg", 65536, GzipFormat))
    }

    @TestCase
    func enc_gz_st4_lcg_gz(): Unit {
        @Assert(checkStream("enc_gz_st4_lcg.gz", "lcg", 65536, GzipFormat))
    }

    @TestCase
    func enc_gz_ml1_text_gz(): Unit {
        @Assert(checkStream("enc_gz_ml1_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_ml2_text_gz(): Unit {
        @Assert(checkStream("enc_gz_ml2_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_ml3_text_gz(): Unit {
        @Assert(checkStream("enc_gz_ml3_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_ml4_text_gz(): Unit {
        @Assert(checkStream("enc_gz_ml4_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_ml5_text_gz(): Unit {
        @Assert(checkStream("enc_gz_ml5_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_ml6_text_gz(): Unit {
        @Assert(checkStream("enc_gz_ml6_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_ml7_text_gz(): Unit {
        @Assert(checkStream("enc_gz_ml7_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_ml8_text_gz(): Unit {
        @Assert(checkStream("enc_gz_ml8_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_ml9_text_gz(): Unit {
        @Assert(checkStream("enc_gz_ml9_text.gz", "text", 66000, GzipFormat))
    }

    @TestCase
    func enc_gz_wb25_mixed_gz(): Unit {
        @Assert(checkStream("enc_gz_wb25_mixed.gz", "mixed", 98304, GzipFormat))
    }

    @TestCase
    func enc_gz_wb26_mixed_gz(): Unit {
        @Assert(checkStream("enc_gz_wb26_mixed.gz", "mixed", 98304, GzipFormat))
    }

    @TestCase
    func enc_gz_wb27_mixed_gz(): Unit {
        @Assert(checkStream("enc_gz_wb27_mixed.gz", "mixed", 98304, GzipFormat))
    }

    @TestCase
    func enc_gz_wb28_mixed_gz(): Unit {
        @Assert(checkStream("enc_gz_wb28_mixed.gz", "mixed", 98304, GzipFormat))
    }

    @TestCase
    func enc_gz_wb29_mixed_gz(): Unit {
        @Assert(checkStream("enc_gz_wb29_mixed.gz", "mixed", 98304, GzipFormat))
    }

    @TestCase
    func enc_gz_wb30_mixed_gz(): Unit {
        @Assert(checkStream("enc_gz_wb30_mixed.gz", "mixed", 98304, GzipFormat))
    }

    @TestCase
    func enc_gz_wb31_mixed_gz(): Unit {
        @Assert(checkStream("enc_gz_wb31_mixed.gz", "mixed", 98304, GzipFormat))
    }

    @TestCase
    func enc_df_l0_text_deflate(): Unit {
        @Assert(checkStream("enc_df_l0_text.deflate", "text", 66000, DeflateFormat))
    }

    @TestCase
    func enc_df_l1_text_deflate(): Unit {
        @Assert(checkStream("enc_df_l1_text.deflate", "text", 66000, DeflateFormat))
    }

    @TestCase
    func enc_df_l2_text_deflate(): Unit {
        @Assert(checkStream("enc_df_l2_text.deflate", "text", 66000, DeflateFormat))
    }

    @TestCase
    func enc_df_l3_text_deflate(): Unit {
        @Assert(checkStream("enc_df_l3_text.deflate", "text", 66000, DeflateFormat))
    }

    @TestCase
    func enc_df_l4_text_deflate(): Unit {
        @Assert(checkStream("enc_df_l4_text.deflate", "text", 66000, DeflateFormat))
    }

    @TestCase
    func enc_df_l5_text_deflate(): Unit {
        @Assert(checkStream("enc_df_l5_text.deflate", "text", 66000, DeflateFormat))
    }

    @TestCase
    func enc_df_l6_text_deflate(): Unit {
        @Assert(checkStream("enc_df_l6_text.deflate", "text", 66000, DeflateFormat))
    }

    @TestCase
    func enc_df_l7_text_deflate(): Unit {
        @Assert(checkStream("enc_df_l7_text.deflate", "text", 66000, DeflateFormat))
    }

    @TestCase
    func enc_df_l8_text_deflate(): Unit {
        @Assert(checkStream("enc_df_l8_text.deflate", "text", 66000, DeflateFormat))
    }

    @TestCase
    func enc_df_l9_text_deflate(): Unit {
        @Assert(checkStream("enc_df_l9_text.deflate", "text", 66000, DeflateFormat))
    }

    @TestCase
    func enc_df_wbm14_mixed_deflate(): Unit {
        @Assert(checkStream("enc_df_wbm14_mixed.deflate", "mixed", 98304, DeflateFormat))
    }

    @TestCase
    func enc_df_wbm13_mixed_deflate(): Unit {
        @Assert(checkStream("enc_df_wbm13_mixed.deflate", "mixed", 98304, DeflateFormat))
    }

    @TestCase
    func enc_df_wbm12_mixed_deflate(): Unit {
        @Assert(checkStream("enc_df_wbm12_mixed.deflate", "mixed", 98304, DeflateFormat))
    }

    @TestCase
    func enc_df_wbm11_mixed_deflate(): Unit {
        @Assert(checkStream("enc_df_wbm11_mixed.deflate", "mixed", 98304, DeflateFormat))
    }

    @TestCase
    func enc_df_wbm10_mixed_deflate(): Unit {
        @Assert(checkStream("enc_df_wbm10_mixed.deflate", "mixed", 98304, DeflateFormat))
    }

    @TestCase
    func enc_df_wbm9_mixed_deflate(): Unit {
        @Assert(checkStream("enc_df_wbm9_mixed.deflate", "mixed", 98304, DeflateFormat))
    }

    @TestCase
    func enc_df_st0_zeros_deflate(): Unit {
        @Assert(checkStream("enc_df_st0_zeros.deflate", "zeros", 65536, DeflateFormat))
    }

    @TestCase
    func enc_df_st1_zeros_deflate(): Unit {
        @Assert(checkStream("enc_df_st1_zeros.deflate", "zeros", 65536, DeflateFormat))
    }

    @TestCase
    func enc_df_st2_zeros_deflate(): Unit {
        @Assert(checkStream("enc_df_st2_zeros.deflate", "zeros", 65536, DeflateFormat))
    }

    @TestCase
    func enc_df_st3_zeros_deflate(): Unit {
        @Assert(checkStream("enc_df_st3_zeros.deflate", "zeros", 65536, DeflateFormat))
    }

    @TestCase
    func enc_df_st4_zeros_deflate(): Unit {
        @Assert(checkStream("enc_df_st4_zeros.deflate", "zeros", 65536, DeflateFormat))
    }

    @TestCase
    func emptyPayloadMembers(): Unit {
        @Assert(checkStream("enc_gz_empty_l0.gz", "empty", 0, GzipFormat))
        @Assert(checkStream("enc_gz_empty_l9.gz", "empty", 0, GzipFormat))
        @Assert(checkStream("enc_df_empty.deflate", "empty", 0, DeflateFormat))
    }
}
