/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.io.*
import std.fs.*
import std.env.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

class ResSrcCm <: InputStream & Resource & Seekable {
    private var closed: Bool = false
    private let data: ByteBuffer = ByteBuffer("close-matrix-data".toArray())
    public func read(buffer: Array<Byte>): Int64 {
        if (closed) {
            return 0
        }
        data.read(buffer)
    }
    public func isClosed(): Bool {
        closed
    }
    public func close(): Unit {
        closed = true
    }
    public func seek(sp: SeekPosition): Int64 {
        data.seek(sp)
    }
    public prop position: Int64 {
        get() {
            data.position
        }
    }
    public prop remainLength: Int64 {
        get() {
            data.remainLength
        }
    }
    public prop length: Int64 {
        get() {
            data.length
        }
    }
}

class ResSinkCm <: OutputStream & Resource {
    private var closed: Bool = false
    public let sink: ByteBuffer = ByteBuffer()
    public func write(buffer: Array<Byte>): Unit {
        if (closed) {
            return
        }
        sink.write(buffer)
    }
    public func isClosed(): Bool {
        closed
    }
    public func close(): Unit {
        closed = true
    }
}

func makeFileReadCm(): File {
    let p = "${getTempDirectory().join("cjhunt_cm_hlt.txt")}"
    let w = File(p, OpenMode.Write)
    w.write("file-close-matrix".toArray())
    w.close()
    File(p, OpenMode.Read)
}

func clsCm(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        let s = e.toString()
        var i = 0
        while (i < s.size && s[i] != 58) {
            i += 1
        }
        if (i < s.size) {
            return String.fromUtf8(s.toArray().slice(0, i))
        }
        return s
    }
}

@Test
class TestCloseMatrixBuffered {
    @TestCase
    func bisCloseClassification(): Unit {
        let src = ResSrcCm()
        let bis = BufferedInputStream(src, 4)
        bis.close()
        @Expect(bis.isClosed(), true)
        @Expect(src.isClosed(), true)
        println("OBS cm-bis-read=" + clsCm { let _ = bis.read(Array<Byte>(2, repeat: 0)) })
        println("OBS cm-bis-readbyte=${clsCm { let _ = bis.readByte() }}")
        println("OBS cm-bis-seek=${clsCm { bis.seek(SeekPosition.Begin(0)) }}")
        println("OBS cm-bis-double-close=${clsCm { bis.close() }}")
        @Expect(bis.isClosed(), true)
    }

    @TestCase
    func bosCloseClassification(): Unit {
        let sink = ResSinkCm()
        let bos = BufferedOutputStream(sink, 4)
        bos.close()
        @Expect(bos.isClosed(), true)
        @Expect(sink.isClosed(), true)
        println("OBS cm-bos-write=${clsCm { bos.write("x".toArray()) }}")
        println("OBS cm-bos-flush=${clsCm { bos.flush() }}")
        println("OBS cm-bos-double-close=${clsCm { bos.close() }}")
        @Expect(bos.isClosed(), true)
    }
}

@Test
class TestCloseMatrixStringRW {
    @TestCase
    func srCloseClassification(): Unit {
        let src = ResSrcCm()
        let sr = StringReader(src)
        sr.close()
        @Expect(sr.isClosed(), true)
        @Expect(src.isClosed(), true)
        println("OBS cm-sr-read=${clsCm { let _ = sr.read() }}")
        println("OBS cm-sr-readln=${clsCm { let _ = sr.readln() }}")
        println("OBS cm-sr-readtoend=${clsCm { let _ = sr.readToEnd() }}")
        println("OBS cm-sr-double-close=${clsCm { sr.close() }}")
        @Expect(sr.isClosed(), true)
    }

    @TestCase
    func swCloseClassification(): Unit {
        let sink = ResSinkCm()
        let sw = StringWriter(sink)
        sw.close()
        @Expect(sw.isClosed(), true)
        @Expect(sink.isClosed(), true)
        println("OBS cm-sw-write=${clsCm { sw.write("x") }}")
        println("OBS cm-sw-flush=${clsCm { sw.flush() }}")
        println("OBS cm-sw-double-close=${clsCm { sw.close() }}")
        @Expect(sw.isClosed(), true)
    }
}

@Test
class TestCloseMatrixFile {
    @TestCase
    func fileCloseClassification(): Unit {
        let fr = makeFileReadCm()
        fr.close()
        @Expect(fr.isClosed(), true)
        let readShape = clsCm { fr.read(Array<Byte>(2, repeat: 0)) }
        let seekShape = clsCm { fr.seek(SeekPosition.Begin(0)) }
        let posShape = clsCm { let _ = fr.position }
        println("OBS cm-file-read=${readShape} seek=${seekShape} position=${posShape}")
        @Expect(readShape, "FSException")
        @Expect(seekShape, "FSException")
        @Expect(posShape, "FSException")
        let lenShape = clsCm { let _ = fr.length }
        @Expect(lenShape, "NO-THROW")
        println("OBS cm-file-double-close=${clsCm { fr.close() }}")
    }
}

@Test
class TestCloseMatrixTwrStates {
    @TestCase
    func twrInsideOkAfterClosed(): Unit {
        let tw = BufferedInputStream(ResSrcCm(), 4)
        var insideOk = true
        try (r = tw) {
            let k = r.read(Array<Byte>(4, repeat: 0))
            if (k == 0) {
                insideOk = false
            }
            if (r.isClosed()) {
                insideOk = false
            }
        }
        @Expect(insideOk, true)
        @Expect(tw.isClosed(), true)
        println("OBS cm-tw-after-read=${clsCm { let _ = tw.read(Array<Byte>(2, repeat: 0)) }}")
    }

    @TestCase
    func twrExceptionStillCloses(): Unit {
        let tw = BufferedInputStream(ResSrcCm(), 4)
        var caught = false
        try {
            try (r = tw) {
                throw IOException("twr-boom")
            }
        } catch (e: IOException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(tw.isClosed(), true)
    }
}
