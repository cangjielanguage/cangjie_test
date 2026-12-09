/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.net.*
import std.sync.*
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class Test_IPCanonicalPorted {

    @TestCase
    func case_zero_run_selection(): Unit {
        let runs: Array<(String, String)> = [
            ("0001:0002:0003:0004:0005:0006:0000:0008", "1:2:3:4:5:6:0:8"),
            ("0001:0000:0000:0004:0000:0000:0000:0008", "1:0:0:4::8"),
            ("0001:0000:0000:0004:0005:0000:0000:0008", "1::4:5:0:0:8"),
            ("0001:0000:0000:0000:0000:0000:0000:0000", "1::"),
            ("00ae:0000:0000:0000:0000:ffff:0102:0304", "ae::ffff:102:304"),
            ("0008:0009:000a:000b:000c:000d:000e:000f", "8:9:a:b:c:d:e:f"),
            ("1111:2222:3333:4444:5555:6666:7777:8888", "1111:2222:3333:4444:5555:6666:7777:8888")
        ]
        for (pr in runs) {
            let (raw, want) = pr
            let a = IPAddress.parse(raw)
            @Expect(a.toString() == want)
            @Expect(a == IPAddress.parse(want))
        }
        @Expect(IPAddress.parse("::").toString() == "::")
        @Expect(IPAddress.parse("::1").toString() == "::1")
    }

    @TestCase
    func case_v4_embedded_forms(): Unit {
        let m1 = IPAddress.parse("::ffff:192.0.2.33")
        @Expect(m1.toString() == "::ffff:192.0.2.33")
        let m2 = IPAddress.parse("::FFFF:192.0.2.33")
        @Expect(m2 == m1)
        @Expect(m2.toString() == "::ffff:192.0.2.33")
        let v6m = m1 as IPv6Address
        @Expect(v6m.isSome())
        @Expect(v6m.getOrThrow().isIPv4Mapped())
        let c1 = IPAddress.parse("::192.0.2.33")
        @Expect(c1 == IPAddress.parse("::c000:221"))
        let e1 = IPAddress.parse("64:ff9b::192.0.2.33")
        @Expect(e1 == IPAddress.parse("64:ff9b::c000:221"))
        let e2 = IPAddress.parse("2001:db8:122:c000:2:2100:192.0.2.33")
        @Expect(e2 == IPAddress.parse("2001:db8:122:c000:2:2100:c000:221"))
        for (a in [c1, e1, e2]) {
            let v6 = a as IPv6Address
            @Expect(v6.isSome())
            @Expect(!v6.getOrThrow().isIPv4Mapped())
            @Expect(!v6.getOrThrow().isTeredo())
        }
        @Expect(IPAddress.tryParse("2001:db8:122:c000:2:2100:192.0.2.33").isSome())
        for (a in [m1, c1, e1, e2]) {
            @Expect(IPAddress.tryParse(a.toString()) == Some(a))
        }
    }

    @TestCase
    func case_rust_structural_invalids(): Unit {
        let bad = ["255.0.0.01", "255.0.00.0", "255.0.0.00", "1:2:::6:7:8",
            "::127.0.0.1:", "1:2:3:4:5:127.0.0.1", "1:2:3:4:5:6:7:127.0.0.1"]
        for (s in bad) {
            @Expect(IPAddress.tryParse(s).isNone())
            var threw = false
            try {
                let _ = IPAddress.parse(s)
            } catch (e: Exception) {
                threw = true
            }
            @Expect(threw)
        }
    }

    @TestCase
    func case_six_groups_plus_v4_valid(): Unit {
        let a = IPAddress.parse("7:6:5:4:3:2:42.42.42.42")
        @Expect(a == IPAddress.parse("7:6:5:4:3:2:2a2a:2a2a"))
        @Expect(a.toString() == "7:6:5:4:3:2:2a2a:2a2a")
    }
}
