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
import std.unittest.*
import std.unittest.testmacro.*

func strOfB(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func kindOfF(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return e.toString()
    }
}

@Test
class TestCopyMatrix {
    @TestCase
    func copyDocExample13Bytes(): Unit {
        let src = ByteBuffer()
        let dst = ByteBuffer()
        src.write("Hello, World!".toArray())
        let n = copy(src, to: dst)
        @Expect(n, 13)
        dst.seek(SeekPosition.Begin(0))
        @Expect(strOfB(readToEnd(dst)), "Hello, World!")
    }

    @TestCase
    func copyMidPositionRemainderOnly(): Unit {
        let src = ByteBuffer("Hello, World!".toArray())
        src.seek(SeekPosition.Begin(7))
        let dst = ByteBuffer()
        let n = copy(src, to: dst)
        @Expect(n, 6)
        @Expect(strOfB(readToEnd(dst)), "World!")
    }

    @TestCase
    func copyEmptyStreamZero(): Unit {
        let dst = ByteBuffer()
        let n = copy(ByteBuffer(), to: dst)
        @Expect(n, 0)
        @Expect(dst.bytes().size, 0)
    }

    @TestCase
    func copyFromBufferedSource(): Unit {
        let bis = BufferedInputStream(ByteBuffer("abcdef".toArray()), 3)
        let dst = ByteBuffer()
        let n = copy(bis, to: dst)
        @Expect(n, 6)
        @Expect(strOfB(readToEnd(dst)), "abcdef")
    }

    @TestCase
    func copyFromChainedSource(): Unit {
        let ch = ChainedInputStream([ByteBuffer("ab".toArray()), ByteBuffer("cd".toArray())])
        let dst = ByteBuffer()
        let n = copy(ch, to: dst)
        @Expect(n, 4)
        @Expect(strOfB(readToEnd(dst)), "abcd")
    }

    @TestCase
    func copyToMultiOutputStream(): Unit {
        let mo1 = ByteBuffer()
        let mo2 = ByteBuffer()
        let mo = MultiOutputStream([mo1, mo2])
        let bis = BufferedInputStream(ByteBuffer("multi".toArray()), 2)
        let n = copy(bis, to: mo)
        @Expect(n, 5)
        @Expect(strOfB(readToEnd(mo1)), "multi")
        @Expect(strOfB(readToEnd(mo2)), "multi")
    }

    @TestCase
    func copyAppendsAfterExistingUnreadData(): Unit {
        let src = ByteBuffer("ab".toArray())
        let dst = ByteBuffer()
        dst.write("XY".toArray())
        let n = copy(src, to: dst)
        @Expect(n, 2)
        let got = dst.bytes()
        var ok = got.size == 4 && got[0] == 88 && got[1] == 89 && got[2] == 97 && got[3] == 98
        @Expect(ok, true)
    }
}

@Test
class TestReadStringMatrix {
    @TestCase
    func readStringAsciiDocExample(): Unit {
        @Expect(readString(ByteBuffer("Hello, World!".toArray())), "Hello, World!")
    }

    @TestCase
    func readStringCjkEmojiRoundtrip(): Unit {
        @Expect(readString(ByteBuffer("你好😀abc".toArray())), "你好😀abc")
    }

    @TestCase
    func readStringEmptyStream(): Unit {
        @Expect(readString(ByteBuffer(Array<Byte>())), "")
    }

    @TestCase
    func readStringAfterPartialRead(): Unit {
        let s = ByteBuffer("Hi".toArray())
        s.read(Array<Byte>(1, repeat: 0))
        @Expect(readString(s), "i")
    }

    @TestCase
    func readStringInvalidUtf8ExactDocMessage(): Unit {
        let bad = ByteBuffer()
        bad.write([0xC3, 0x28, 0x48, 0x65, 0x6C, 0x6C, 0x6F])
        var msg = ""
        try {
            let _ = readString(bad)
        } catch (e: ContentFormatException) {
            msg = e.message
        }
        @Expect(msg,
            "Invalid UTF-8: byte sequence starting at index '0' is not a valid 2-byte UTF-8 encoding.")
    }

    @TestCase
    func readStringInvalidIndexReflectsRemainder(): Unit {
        let bad = ByteBuffer("ab".toArray())
        bad.write([0xC3, 0x28])
        var msg = ""
        try {
            let _ = readString(bad)
        } catch (e: ContentFormatException) {
            msg = e.message
        }
        @Expect(msg,
            "Invalid UTF-8: byte sequence starting at index '2' is not a valid 2-byte UTF-8 encoding.")
    }

    @TestCase
    func readStringTruncatedMultibyteThrows(): Unit {
        let bad = ByteBuffer()
        bad.write([0xE4, 0xB8])
        var msg = ""
        try {
            let _ = readString(bad)
        } catch (e: ContentFormatException) {
            msg = e.message
        }
        @Expect(msg, "Invalid UTF-8: need 3 bytes from index '0', but only '2' byte(s) available.")
    }

    @TestCase
    func readStringLoneContinuationThrows(): Unit {
        let bad = ByteBuffer()
        bad.write([0x80])
        var msg = ""
        try {
            let _ = readString(bad)
        } catch (e: ContentFormatException) {
            msg = e.message
        }
        @Expect(msg,
            "Invalid UTF-8: unexpected continuation byte '128' at index '0' (missing leading byte).")
    }

    @TestCase
    func readStringOverlongAndSurrogateRejected(): Unit {
        let bad1 = ByteBuffer()
        bad1.write([0xC0, 0x80])
        @Expect(kindOfF { let _ = readString(bad1) }.startsWith("ContentFormatException"), true)
        let bad2 = ByteBuffer()
        bad2.write([0xED, 0xA0, 0x80])
        @Expect(kindOfF { let _ = readString(bad2) }.startsWith("ContentFormatException"), true)
    }

    @TestCase
    func readToEndSemantics(): Unit {
        let s = ByteBuffer("Hello, World!".toArray())
        @Expect(strOfB(readToEnd(s)), "Hello, World!")
        @Expect(readToEnd(s).size, 0)
        @Expect(readToEnd(ByteBuffer(Array<Byte>())).size, 0)
        let s2 = ByteBuffer("abcdef".toArray())
        s2.read(Array<Byte>(2, repeat: 0))
        @Expect(strOfB(readToEnd(s2)), "cdef")
        let bis = BufferedInputStream(ByteBuffer("buf".toArray()))
        @Expect(strOfB(readToEnd(bis)), "buf")
    }

    @TestCase
    func readStringUncheckedValidContent(): Unit {
        let s = ByteBuffer("Hello, World!".toArray())
        @Expect(unsafe { readStringUnchecked(s) }, "Hello, World!")
    }
}

@Test
class TestExceptionMessages {
    @TestCase
    func contentFormatExceptionMessages(): Unit {
        @Expect(ContentFormatException().message, "")
        @Expect(ContentFormatException("数据格式不正确").message, "数据格式不正确")
    }

    @TestCase
    func ioExceptionMessage(): Unit {
        @Expect(IOException("文件读取失败").message, "文件读取失败")
    }
}
