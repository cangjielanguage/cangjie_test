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

func strOfD(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func fmtD(fn: (StringWriter<ByteBuffer>) -> Unit): String {
    let out = ByteBuffer()
    let sw = StringWriter(out)
    fn(sw)
    sw.flush()
    strOfD(readToEnd(out))
}

func zero64D(): Float64 {
    0.0
}

@Test
class TestStringWriterFloatFormat {
    @TestCase
    func redFloat64WriteShouldPreserveValue(): Unit {
        @Expect(fmtD { w => w.write(3.141592653589793) } == "3.141593", false)
        @Expect(fmtD { w => w.write(0.1 + 0.2) } == "0.300000", false)
        @Expect(fmtD { w => w.write(5.0e-324) } == "0.000000", false)
        @Expect(fmtD { w => w.write(5.0e-324) } == "0.0", false)
    }

    @TestCase
    func redFloat32And16WriteShouldPreserveValue(): Unit {
        @Expect(fmtD { w => w.write(3.14159f32) } == "3.141590", false)
        @Expect(fmtD { w => w.write(0.1f32) } == "0.100000", false)
    }

    @TestCase
    func redDocExamplesShouldPreservePrecision(): Unit {
        @Expect(fmtD { w => w.write(123.456) } == "123.456000", false)
    }

    @TestCase
    func redLargeMagnitudeShouldUseCompactForm(): Unit {
        let s = fmtD { w => w.write(1.0e308) }
        @Expect(s.size <= 24, true)
    }

    @TestCase
    func floatSpecialValuesLowercase(): Unit {
        @Expect(fmtD { w => w.write(0.0 / zero64D()) }, "nan")
        @Expect(fmtD { w => w.write(1.0 / zero64D()) }, "inf")
        @Expect(fmtD { w => w.write(-1.0 / zero64D()) }, "-inf")
    }

    @TestCase
    func f16BitExactValuePreserved(): Unit {
        @Expect(fmtD { w => w.write(3.14f16) }, "3.140625")
    }
}
