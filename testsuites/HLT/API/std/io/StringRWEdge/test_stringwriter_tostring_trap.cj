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

func flushToStr(fn: (StringWriter<ByteBuffer>) -> Unit): String {
    let out = ByteBuffer()
    let sw = StringWriter(out)
    fn(sw)
    sw.flush()
    strOfB(readToEnd(out))
}

@Test
class TestStringWriterToStringOverload {
    @TestCase
    func redWriteByteArrayShouldEmitRawBytes(): Unit {
        let got = flushToStr { w => w.write("wdata".toArray()) }
        @Expect(got, "wdata")
    }

    @TestCase
    func stringOverloadWritesRawBytes(): Unit {
        let got = flushToStr { w => w.write("wdata") }
        @Expect(got, "wdata")
    }
}

@Test
class TestStringWriterFormatting {
    @TestCase
    func writeBoolConcatenates(): Unit {
        @Expect(flushToStr { w => w.write(true); w.write(false) }, "truefalse")
    }

    @TestCase
    func writeFloat16Exact(): Unit {
        @Expect(flushToStr { w => w.write(3.14f16) }, "3.140625")
    }

    @TestCase
    func writeFloat32Exact(): Unit {
        @Expect(flushToStr { w => w.write(3.14159f32) }, "3.141590")
    }

    @TestCase
    func writeFloat64Exact(): Unit {
        @Expect(flushToStr { w => w.write(3.141592653589793) }, "3.141593")
    }

    @TestCase
    func writeIntExtremesExact(): Unit {
        @Expect(flushToStr { w => w.write(Int64.Min) }, "-9223372036854775808")
        @Expect(flushToStr { w => w.write(Int64.Max) }, "9223372036854775807")
    }

    @TestCase
    func writeUInt64MaxExact(): Unit {
        @Expect(flushToStr { w => w.write(UInt64.Max) }, "18446744073709551615")
    }

    @TestCase
    func writeRuneCjkAndEmoji(): Unit {
        @Expect(flushToStr { w => w.write(r'A'); w.write(r'中') }, "A中")
        @Expect(flushToStr { w => w.write(r'😀') }, "😀")
    }

    @TestCase
    func writeStringCjk(): Unit {
        @Expect(flushToStr { w => w.write("你好，世界！") }, "你好，世界！")
    }

    @TestCase
    func writelnAddsSeparator(): Unit {
        @Expect(flushToStr { w => w.write("Hello"); w.writeln(); w.write("World!") },
            "Hello\nWorld!")
        @Expect(flushToStr { w => w.writeln(true); w.writeln(false) }, "true\nfalse\n")
        @Expect(flushToStr { w => w.writeln(123.456) }, "123.456000\n")
    }

    @TestCase
    func smallWriteInvisibleBeforeFlush(): Unit {
        let out = ByteBuffer()
        let sw = StringWriter(out)
        sw.write("Hi")
        @Expect(out.bytes().size, 0)
        sw.flush()
        @Expect(strOfB(readToEnd(out)), "Hi")
    }

    @TestCase
    func bigWriteAutoFlushBeyond4096(): Unit {
        let out = ByteBuffer()
        let sw = StringWriter(out)
        let big = Array<Byte>(5000, repeat: 97)
        sw.write(strOfB(big))
        @Expect(out.bytes().size, 5000)
        sw.flush()
        @Expect(out.bytes().size, 5000)
    }
}
