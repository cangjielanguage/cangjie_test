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
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

enum UExpect {
    | UValid
    | UInvalid
}

class UCase {
    let name: String
    let bytes: Array<Byte>
    let invalid: Bool
    init(name: String, bytes: Array<Byte>, invalid: Bool) {
        this.name = name
        this.bytes = bytes
        this.invalid = invalid
    }
}

func uCases(): ArrayList<UCase> {
    let cs = ArrayList<UCase>()
    cs.add(UCase("ascii-A", [0x41u8], false))
    cs.add(UCase("nul", [0x00u8], false))
    cs.add(UCase("del-0x7f", [0x7Fu8], false))
    cs.add(UCase("u0080", [0xC2u8, 0x80u8], false))
    cs.add(UCase("u07ff", [0xDFu8, 0xBFu8], false))
    cs.add(UCase("u0800", [0xE0u8, 0xA0u8, 0x80u8], false))
    cs.add(UCase("uffff", [0xEFu8, 0xBFu8, 0xBFu8], false))
    cs.add(UCase("u10000", [0xF0u8, 0x90u8, 0x80u8, 0x80u8], false))
    cs.add(UCase("u10ffff", [0xF4u8, 0x8Fu8, 0xBFu8, 0xBFu8], false))
    cs.add(UCase("bom", [0xEFu8, 0xBBu8, 0xBFu8], false))
    cs.add(UCase("trunc-c2", [0xC2u8], true))
    cs.add(UCase("trunc-e0a0", [0xE0u8, 0xA0u8], true))
    cs.add(UCase("trunc-e0", [0xE0u8], true))
    cs.add(UCase("trunc-f090", [0xF0u8, 0x90u8], true))
    cs.add(UCase("trunc-f09080", [0xF0u8, 0x90u8, 0x80u8], true))
    cs.add(UCase("trunc-f0", [0xF0u8], true))
    cs.add(UCase("trunc-f1-1", [0xF1u8], true))
    cs.add(UCase("trunc-f1-2", [0xF1u8, 0x80u8], true))
    cs.add(UCase("trunc-f4-1", [0xF4u8], true))
    cs.add(UCase("trunc-f4-2", [0xF4u8, 0x8Fu8], true))
    cs.add(UCase("overlong-c0af", [0xC0u8, 0xAFu8], true))
    cs.add(UCase("overlong-c1bf", [0xC1u8, 0xBFu8], true))
    cs.add(UCase("overlong-e080af", [0xE0u8, 0x80u8, 0xAFu8], true))
    cs.add(UCase("overlong-e09f80", [0xE0u8, 0x9Fu8, 0x80u8], true))
    cs.add(UCase("overlong-f08080af", [0xF0u8, 0x80u8, 0x80u8, 0xAFu8], true))
    cs.add(UCase("overlong-f08fbf", [0xF0u8, 0x8Fu8, 0xBFu8, 0xBFu8], true))
    cs.add(UCase("overlong-5byte", [0xF8u8, 0x80u8, 0x80u8, 0x80u8, 0x80u8], true))
    cs.add(UCase("overlong-6byte", [0xFCu8, 0x84u8, 0x80u8, 0x80u8, 0x80u8, 0x80u8], true))
    cs.add(UCase("surrogate-d800", [0xEDu8, 0xA0u8, 0x80u8], true))
    cs.add(UCase("surrogate-dfff", [0xEDu8, 0xAFu8, 0xBFu8], true))
    cs.add(UCase("u110000", [0xF4u8, 0x90u8, 0x80u8, 0x80u8], true))
    cs.add(UCase("f5-leader", [0xF5u8, 0x80u8, 0x80u8, 0x80u8], true))
    cs.add(UCase("fb-5byte", [0xFBu8, 0xBFu8, 0xBFu8, 0xBFu8, 0xBFu8], true))
    cs.add(UCase("fd-6byte", [0xFDu8, 0xBFu8, 0xBFu8, 0xBFu8, 0xBFu8, 0xBFu8], true))
    cs.add(UCase("lone-80", [0x80u8], true))
    cs.add(UCase("lone-bf", [0xBFu8], true))
    cs.add(UCase("lone-80-after-ascii", [0x41u8, 0x80u8], true))
    cs.add(UCase("fe", [0xFEu8], true))
    cs.add(UCase("ff", [0xFFu8], true))
    cs.add(UCase("feff-pair", [0xFEu8, 0xFFu8], true))
    cs.add(UCase("e0-wrong-cont", [0xE0u8, 0x28u8, 0xAFu8], true))
    cs.add(UCase("f0-wrong-cont", [0xF0u8, 0x28u8, 0x8Cu8, 0x28u8], true))
    cs.add(UCase("c2-wrong-cont", [0xC2u8, 0x28u8], true))
    cs.add(UCase("valid-then-invalid", [0x41u8, 0x42u8, 0xC3u8, 0x28u8], true))
    cs.add(UCase("cjk-then-truncated", [0xE4u8, 0xBDu8, 0xA0u8, 0xE5u8], true))
    cs.add(UCase("nul-in-middle", [0x61u8, 0x00u8, 0x62u8], false))
    var many = ArrayList<Byte>()
    for (_ in 0..100) {
        for (x in [0xE4u8, 0xBDu8, 0xA0u8]) {
            many.add(x)
        }
    }
    cs.add(UCase("cjk-x100", many.toArray(), false))
    cs
}

func probeStrU(body: () -> String): String {
    try {
        let _ = body()
        return "OK"
    } catch (e: ContentFormatException) {
        return "CFE"
    } catch (e: Exception) {
        return "OTHER"
    }
}

func probeOk(body: () -> String): Bool {
    probeStrU(body).startsWith("OK")
}

func probeCfe(body: () -> String): Bool {
    probeStrU(body).startsWith("CFE")
}

@Test
class TestUtf8DecoderCorpus {
    @TestCase
    func crossApiConsistency(): Unit {
        var ok = true
        for (c in uCases()) {
            let r1 = probeStrU { readString(ByteBuffer(c.bytes)) }
            let r2 = probeStrU { StringReader(ByteBuffer(c.bytes)).readToEnd() }
            if (r1.startsWith("OK") != r2.startsWith("OK") || r1.startsWith("CFE") != r2.startsWith("CFE")) {
                ok = false
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func validCasesRoundtrip(): Unit {
        var fail = 0
        for (c in uCases()) {
            if (!c.invalid) {
                let s = readString(ByteBuffer(c.bytes))
                if (s.toArray() != c.bytes) {
                    fail += 1
                }
            }
        }
        @Expect(fail, 0)
    }

    @TestCase
    func invalidCasesRejectedAsCfe(): Unit {
        var miss = 0
        for (c in uCases()) {
            if (c.invalid) {
                let r = probeStrU { readString(ByteBuffer(c.bytes)) }
                if (!r.startsWith("CFE")) {
                    miss += 1
                }
            }
        }
        @Expect(miss, 0)
    }

    @TestCase
    func noUndocumentedExceptionTypes(): Unit {
        var other = 0
        for (c in uCases()) {
            if (probeStrU { readString(ByteBuffer(c.bytes)) }.startsWith("OTHER")) {
                other += 1
            }
            if (probeStrU { StringReader(ByteBuffer(c.bytes)).readToEnd() }.startsWith("OTHER")) {
                other += 1
            }
        }
        @Expect(other, 0)
    }

    @TestCase
    func validCasesNotRejected(): Unit {
        var falsePos = 0
        for (c in uCases()) {
            if (!c.invalid) {
                if (!probeOk { readString(ByteBuffer(c.bytes)) }) {
                    falsePos += 1
                }
            }
        }
        @Expect(falsePos, 0)
    }

    @TestCase
    func readerApiAgreesWithStringApiOnValidity(): Unit {
        var ok = true
        for (c in uCases()) {
            let ok1 = probeOk { readString(ByteBuffer(c.bytes)) }
            let ok2 = probeOk { StringReader(ByteBuffer(c.bytes)).readToEnd() }
            if (ok1 != ok2) {
                ok = false
            }
        }
        @Expect(ok, true)
    }
}
