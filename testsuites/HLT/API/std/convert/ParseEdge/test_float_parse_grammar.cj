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


import std.unittest.*
import std.unittest.testmacro.*
import std.convert.*

func probeS(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return e.toString()
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

@Test
class TestFloatParseGrammar {
    @TestCase
    func hexFloat(): Unit {
        @Expect(Float64.parse("0x1.8p3"), 12.0)
        @Expect(Float64.parse("0x1p0"), 1.0)
        @Expect(Float64.parse("0x.8p1"), 1.0)
        @Expect(Float64.parse("0x10"), 16.0)
        @Expect(Float64.tryParse("0x1.8p3"), Some(12.0))
    }

    @TestCase
    func suffixRejected(): Unit {
        @Expect(probeS({ => let _ = Float64.parse("1.5f") }).contains("IllegalArgumentException"), true)
        @Expect(probeS({ => let _ = Float64.parse("1.5F") }).contains("IllegalArgumentException"), true)
        @Expect(probeS({ => let _ = Float64.parse("1.5d") }).contains("IllegalArgumentException"), true)
        @Expect(probeS({ => let _ = Float64.parse("1.5D") }).contains("IllegalArgumentException"), true)
    }

    @TestCase
    func signAndWhitespace(): Unit {
        @Expect(Float64.parse("+1.5"), 1.5)
        @Expect(Float64.parse("-1.5"), -1.5)
        @Expect(Float64.parse(" 1.5"), 1.5)
        @Expect(Float64.parse("1.5 "), 1.5)
        @Expect(Float64.parse("\t1.5"), 1.5)
        @Expect(probeS({ => let _ = Float64.parse("1_000.5") }).contains("IllegalArgumentException"), true)
    }

    @TestCase
    func infNanCase(): Unit {
        @Expect(Float64.parse("Infinity").isInf(), true)
        @Expect(Float64.parse("+Infinity").isInf(), true)
        @Expect(Float64.parse("-Infinity").isInf() && Float64.parse("-Infinity") < 0.0, true)
        @Expect(Float64.parse("INFINITY").isInf(), true)
        @Expect(Float64.parse("NAN").isNaN(), true)
    }

    @TestCase
    func overflowAndInvalid(): Unit {
        @Expect(Float64.parse("1e-4000"), 0.0)
        @Expect(Float64.parse("1e4000").isInf(), true)
        @Expect(Float64.parse(".5"), 0.5)
        @Expect(Float64.parse("5."), 5.0)
        @Expect(probeS({ => let _ = Float64.parse("1e") }).contains("IllegalArgumentException"), true)
        @Expect(probeS({ => let _ = Float64.parse("1e+") }).contains("IllegalArgumentException"), true)
        @Expect(probeS({ => let _ = Float64.parse(".") }).contains("IllegalArgumentException"), true)
        @Expect(probeS({ => let _ = Float64.parse("") }).contains("empty"), true)
        @Expect(probeS({ => let _ = Float64.parse("--1") }).contains("IllegalArgumentException"), true)
        @Expect(probeS({ => let _ = Float64.parse("1.5e") }).contains("IllegalArgumentException"), true)
    }

    @TestCase
    func pathologicalLiterals(): Unit {
        let g1 = Float64.parse("2.2250738585072012e-308")
        @Expect(g1 == Float64.MinNormal, true)
        @Expect(g1 == 2.2250738585072012e-308, true)
        let g2 = Float64.parse("2.2250738585072011360574097967061312803086720858825906987559173925258830974234749213612061508704810611454e-308")
        @Expect(g2 > 0.0 && g2 < Float64.MinNormal && g2 != g1, true)
        @Expect(Float64.parse("2.2250738585072013e-308") == Float64.MinNormal, true)
        @Expect(Float64.parse("0." + ("0" * 1000) + "1"), 0.0)
        @Expect(Float64.parse("1" + ("0" * 10000) + "e-4000").isInf(), true)
    }

    @TestCase
    func f16Parse(): Unit {
        @Expect(Float16.parse("1.5"), Float16(1.5))
        @Expect(Float16.parse("0x1p0"), Float16(1.0))
    }
}
