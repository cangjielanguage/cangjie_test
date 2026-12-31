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
import std.collection.*
import std.env.*
import std.unittest.*
import std.unittest.testmacro.*

func strOfT(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func tmpT(name: String): String {
    "${getTempDirectory().join("cjhunt_hlt_${name}")}"
}

func resetT(p: String): Unit {
    let f = File(p, OpenMode.Write)
    f.close()
}

@Test
class TestFileAppendSeekable {
    @TestCase
    func redAppendModeSeekableShouldWork(): Unit {
        let p = tmpT("t10.txt")
        resetT(p)
        let f = File(p, Append)
        f.write("first".toArray())
        var threw = ""
        try {
            let _ = f.position
        } catch (e: Exception) {
            threw = e.toString()
        }
        @Expect(threw, "")
        f.close()
    }

    @TestCase
    func appendWriteAndLengthWork(): Unit {
        let p = tmpT("t10b.txt")
        resetT(p)
        let f = File(p, Append)
        f.write("first".toArray())
        @Expect(f.length, 5)
        f.write("+second".toArray())
        @Expect(f.length, 12)
        f.close()
        let fr = File(p, OpenMode.Read)
        @Expect(strOfT(readToEnd(fr)), "first+second")
        fr.close()
    }

    @TestCase
    func writeModeTruncates(): Unit {
        let p = tmpT("t5.txt")
        resetT(p)
        let fa = File(p, Append)
        fa.write("0123456789".toArray())
        fa.close()
        let fb = File(p, OpenMode.Write)
        @Expect(fb.length, 0)
        fb.write("ab".toArray())
        fb.close()
        let fc = File(p, OpenMode.Read)
        @Expect(strOfT(readToEnd(fc)), "ab")
        fc.close()
    }

    @TestCase
    func readWriteCursorShared(): Unit {
        let p = tmpT("t6.txt")
        resetT(p)
        let f = File(p, ReadWrite)
        f.write("abcdef".toArray())
        f.seek(SeekPosition.Begin(0))
        let two = Array<Byte>(2, repeat: 0)
        f.read(two)
        @Expect(strOfT(two), "ab")
        @Expect(f.position, 2)
        f.write("XY".toArray())
        @Expect(f.length, 6)
        f.seek(SeekPosition.Begin(0))
        @Expect(strOfT(readToEnd(f)), "abXYef")
        f.close()
    }

    @TestCase
    func gapWriteZeroFillsOnRealFile(): Unit {
        let p = tmpT("t7.txt")
        resetT(p)
        let f = File(p, ReadWrite)
        f.write("abc".toArray())
        f.seek(SeekPosition.End(3))
        f.write("X".toArray())
        @Expect(f.length, 7)
        f.seek(SeekPosition.Begin(0))
        let all = readToEnd(f)
        @Expect(all.size, 7)
        var ok = all[3] == 0 && all[4] == 0 && all[5] == 0 && all[6] == 88
        @Expect(ok, true)
        f.close()
    }

    @TestCase
    func readOnMissingFileThrows(): Unit {
        var threw = false
        try {
            let _ = File(tmpT("no_such_file_928.txt"), OpenMode.Read)
        } catch (e: FSException) {
            threw = true
        }
        @Expect(threw, true)
    }

    @TestCase
    func fileThroughBufferedRoundtrip(): Unit {
        let p = tmpT("t1.txt")
        resetT(p)
        let f1 = File(p, Append)
        let bos = BufferedOutputStream(f1, 8)
        bos.write("你好😀file".toArray())
        bos.flush()
        @Expect(f1.length, 14)
        let fr = File(p, OpenMode.Read)
        let bis = BufferedInputStream(fr, 5)
        var acc = ArrayList<Byte>()
        while (true) {
            let b = Array<Byte>(16, repeat: 0)
            let k = bis.read(b)
            if (k == 0) {
                break
            }
            for (i in 0..k) {
                acc.add(b[i])
            }
        }
        @Expect(strOfT(acc.toArray()), "你好😀file")
        fr.close()
        f1.close()
    }

    @TestCase
    func copyBetweenFileAndByteBuffer(): Unit {
        let p = tmpT("t1.txt")
        let f = File(p, OpenMode.Read)
        let dst = ByteBuffer()
        let n = copy(f, to: dst)
        @Expect(n, 14)
        @Expect(strOfT(readToEnd(dst)), "你好😀file")
        f.close()
    }

    @TestCase
    func tryWithResourcesClosesFile(): Unit {
        let p = tmpT("t1.txt")
        let f = File(p, OpenMode.Read)
        try (r = f) {
            let b = Array<Byte>(4, repeat: 0)
            let _ = r.read(b)
            @Expect(r.isClosed(), false)
        }
        @Expect(f.isClosed(), true)
    }
}
