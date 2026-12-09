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
import stdx.compress.*
import stdx.compress.tar.*
import stdx.compress.zlib.*
import std.unittest.*
import std.unittest.testmacro.*

class TrickleStream <: InputStream {
    let data: Array<UInt8>
    var pos: Int64 = 0
    let chunk: Int64
    init(d: Array<UInt8>, chunkSize: Int64) {
        data = d
        chunk = chunkSize
    }
    public func read(outBuf: Array<Byte>): Int64 {
        if (pos >= data.size) { return 0 }
        let want = if (outBuf.size < chunk) { outBuf.size } else { chunk }
        var n: Int64 = 0
        while (n < want && pos < data.size) {
            outBuf[n] = data[pos]
            pos += 1
            n += 1
        }
        return n
    }
    public func close(): Unit { }
}

func equals(a: Array<UInt8>, b: Array<UInt8>): Bool {
    if (a.size != b.size) { return false }
    var i: Int64 = 0
    while (i < a.size) {
        if (a[i] != b[i]) { return false }
        i += 1
    }
    return true
}

func payloadText(): Array<UInt8> {
    let line: Array<UInt8> = "trickle source contract test payload line\n".toArray()
    let out = Array<UInt8>(line.size * 200, repeat: 0)
    var off: Int64 = 0
    while (off < out.size) {
        var j: Int64 = 0
        while (j < line.size) { out[off + j] = line[j]; j += 1 }
        off += line.size
    }
    return out
}

func compressGz(src: Array<UInt8>): Array<UInt8> {
    let out = ByteBuffer()
    let cis = CompressInputStream(ByteBuffer(src), wrap: GzipFormat, compressLevel: DefaultCompression)
    let b = Array<UInt8>(4096, repeat: 0)
    while (true) {
        let n = cis.read(b)
        if (n == 0) { break }
        out.write(b[0..n])
    }
    cis.close()
    return readToEnd(out)
}

func decompressAll(src: Array<UInt8>, wrap: WrapType): Array<UInt8> {
    let out = ByteBuffer()
    let dis = DecompressInputStream(ByteBuffer(src), wrap: wrap)
    let b = Array<UInt8>(4096, repeat: 0)
    while (true) {
        let n = dis.read(b)
        if (n == 0) { break }
        out.write(b[0..n])
    }
    dis.close()
    return readToEnd(out)
}

@Test
class TestZlibTrickleSource {
    @TestCase
    func trickle1ByteGzipDecode(): Unit {
        let data = payloadText()
        let gz = compressGz(data)
        let out = ByteBuffer()
        let dis = DecompressInputStream(TrickleStream(gz, 1), wrap: GzipFormat)
        let b = Array<UInt8>(4096, repeat: 0)
        while (true) {
            let n = dis.read(b)
            if (n == 0) { break }
            out.write(b[0..n])
        }
        dis.close()
        @Assert(equals(readToEnd(out), data))
    }

    @TestCase
    func trickle3ByteDeflateDecode(): Unit {
        let data = payloadText()
        let gz = compressGz(data)
        let df = decompressAll(gz, GzipFormat) // placeholder to keep sym; raw product:
        let out = ByteBuffer()
        let cw = CompressOutputStream(out, wrap: DeflateFormat, compressLevel: DefaultCompression)
        cw.write(data)
        cw.close()
        let raw = readToEnd(out)
        let d2 = DecompressInputStream(TrickleStream(raw, 3), wrap: DeflateFormat)
        let o2 = ByteBuffer()
        let b = Array<UInt8>(4096, repeat: 0)
        while (true) {
            let n = d2.read(b)
            if (n == 0) { break }
            o2.write(b[0..n])
        }
        d2.close()
        @Assert(equals(readToEnd(o2), data))
    }

    @TestCase
    func compressFromTrickleSource(): Unit {
        let data = payloadText()
        let out = ByteBuffer()
        let cis = CompressInputStream(TrickleStream(data, 1), wrap: GzipFormat, compressLevel: BestCompression)
        let b = Array<UInt8>(4096, repeat: 0)
        while (true) {
            let n = cis.read(b)
            if (n == 0) { break }
            out.write(b[0..n])
        }
        cis.close()
        @Assert(equals(decompressAll(readToEnd(out), GzipFormat), data))
    }

    @TestCase
    func tarReaderOverTrickleSource(): Unit {
        let tmp = "trickle_src_file.txt"
        File.writeTo(Path(tmp), payloadText())
        let tarBuf = ByteBuffer()
        let w = TarWriter(tarBuf, TarEntryFormat.Ustar)
        w.write(File(Path(tmp), Read).info, entryName: "trickle_src_file.txt")
        w.finish()
        let tarBytes = readToEnd(tarBuf)
        var count: Int64 = 0
        var name = ""
        for (e in TarReader(TrickleStream(tarBytes, 1)).iterator()) {
            count += 1
            name = e.name
            if (let Some(s) <- e.stream) {
                let acc = ByteBuffer()
                let b = Array<UInt8>(4096, repeat: 0)
                while (true) {
                    let n = s.read(b)
                    if (n == 0) { break }
                    acc.write(b[0..n])
                }
                if (!equals(readToEnd(acc), payloadText())) { count = -1 }
            }
        }
        @Assert(count, 1)
        @Assert(name, "trickle_src_file.txt")
        removeIfExists(Path(tmp))
    }

    @TestCase
    func targzipExtractFromTrickleStream(): Unit {
        let staging = "trickle_tgz_stage"
        try { removeIfExists(Path(staging), recursive: true) } catch (e: Exception) { }
        try { removeIfExists(Path("trickle_tgz_dest"), recursive: true) } catch (e: Exception) { }
        Directory.create(Path(staging))
        File.writeTo(Path(staging + "/leaf.txt"), "trickle tgz leaf".toArray())
        TarGzip.archive(fromDir: Path(staging), filter: {_: Path => true},
            destFile: Path("trickle_probe.tar.gz"), includeBaseDirectory: true)
        let gzBytes = File.readFrom(Path("trickle_probe.tar.gz"))
        let dest = "trickle_tgz_dest"
        Directory.create(Path(dest))
        TarGzip.extract(fromStream: TrickleStream(gzBytes, 2), destDir: Path(dest), overwrite: false)
        @Assert(equals(File.readFrom(Path(dest + "/trickle_tgz_stage/leaf.txt")), "trickle tgz leaf".toArray()))
        removeIfExists(Path("trickle_probe.tar.gz"))
        removeIfExists(Path(staging + "/leaf.txt"))
        removeIfExists(Path(staging), recursive: true)
        removeIfExists(Path(dest), recursive: true)
    }
}
