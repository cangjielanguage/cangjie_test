/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC:  %compiler %cmp_opt %f -o %output --test
// RUN-EXEC: %run %run_opt %output


import std.time.*
import std.unittest.*
import std.unittest.testmacro.*

func probeP(fn: () -> Unit): String {
    try {
        fn()
        return "NO-THROW"
    } catch (e: Exception) {
        return "EX ${e.toString()}"
    } catch (e: Error) {
        return "ERR ${e.toString()}"
    }
}

func roundtripOk(d: DateTime, pattern: String): Bool {
    try {
        let _ = DateTime.parse(d.format(pattern), pattern)
        return true
    } catch (e: Exception) {
        return false
    }
}

@Test
class TestTimeRfcZone {

    @TestCase
    func epoch0FieldsGreen(): Unit {
        let e0 = DateTime.fromUnixTimeStamp(Duration.second * 0)
        @Expect(e0.year, 1970)
        @Expect(e0.month, Month.January)
        @Expect(e0.dayOfMonth, 1)
        @Expect(e0.dayOfWeek, DayOfWeek.Thursday)
        @Expect(e0.hour, 0)
        @Expect(e0.toUnixTimeStamp(), Duration.Zero)
    }

    @TestCase
    func negativeEpochGreen(): Unit {
        let neg = DateTime.fromUnixTimeStamp(Duration.second * -1)
        @Expect(neg.format("yyyy-MM-dd HH:mm:ss"), "1969-12-31 23:59:59")
    }

    @TestCase
    func offsetFoldGreen(): Unit {
        let e1 = DateTime.fromUnixTimeStamp(Duration.second * 1765159200)
        let cn = DateTime.parse("2025-12-08T10:00:00+08:00")
        @Expect(cn.toUnixTimeStamp(), e1.toUnixTimeStamp())
    }

    @TestCase
    func noZoneSuffixThrowsGreen(): Unit {
        let r = probeP({ => let _ = DateTime.parse("2025-12-08T02:00:00") })
        @Expect(r.contains("TimeParseException"), true)
        let z = probeP({ => let _ = DateTime.parse("2025-12-08T02:00:00Z") })
        @Expect(z, "NO-THROW")
    }

    @TestCase
    func rfc822PatternGreen(): Unit {
        let wz = DateTime.parse("2025-12-08T02:00:00Z")
        @Expect(wz.format(DateTimeFormat.RFC822), "01 08 Dec 25 02:00:00 GMT")
    }

    @TestCase
    func rfc1123FormatBaselineGreen(): Unit {
        let wz = DateTime.parse("2025-12-08T02:00:00Z")
        @Expect(wz.format(DateTimeFormat.RFC1123), "Mon, 08 Dec 2025 02:00:00 GMT")
    }

    @TestCase
    func rfc850FormatBaselineGreen(): Unit {
        let wz = DateTime.parse("2025-12-08T02:00:00Z")
        @Expect(wz.format(DateTimeFormat.RFC850), "Monday, 08-Dec-25 02:00:00 GMT")
    }

    @TestCase
    func rfc3339RoundtripGreen(): Unit {
        let wz = DateTime.parse("2025-12-08T02:00:00Z")
        let ok = roundtripOk(wz, DateTimeFormat.RFC3339)
        @Expect(ok, true)
    }

    @TestCase
    func gmtToUtcReplacementGreen(): Unit {
        let wz = DateTime.parse("2025-12-08T02:00:00Z")
        let f = wz.format(DateTimeFormat.RFC1123)
        let back = DateTime.parse(f.replace("GMT", "UTC"), DateTimeFormat.RFC1123)
        @Expect(back == wz, true)
        @Expect(back.toUnixTimeStamp(), wz.toUnixTimeStamp())
    }

    @TestCase
    func singleArgParseZOnlyGreen(): Unit {
        @Expect(probeP({ => let _ = DateTime.parse("2025-12-08T02:00:00Z") }), "NO-THROW")
        @Expect(probeP({ => let _ = DateTime.parse("2025-12-08T02:00:00 UTC") }).contains("TimeParseException"), true)
    }

    @TestCase
    func tzLoadInvalidThrowsInvalidDataGreen(): Unit {
        @Expect(probeP({ => let _ = TimeZone.load("Invalid/Zone") }).contains("InvalidDataException"), true)
        @Expect(probeP({ => let _ = TimeZone.load("UTC") }), "NO-THROW")
    }

    @TestCase
    func monthOfBoundsGreen(): Unit {
        @Expect(probeP({ => let _ = Month.of(13) }).contains("Invalid month: expected 1 to 12, got 13"), true)
        @Expect(Month.of(1), Month.January)
    }

    @TestCase
    func monoTimeOrderingGreen(): Unit {
        let m1 = MonoTime.now()
        let m2 = MonoTime.now()
        @Expect((m2 - m1) >= Duration.Zero, true)
        @Expect((m1 - m2) <= Duration.Zero || m1 == m2, true)
    }


    @TestCase
    func rfc1123RoundtripRedPin(): Unit {
        let wz = DateTime.parse("2025-12-08T02:00:00Z")   // zoneId="GMT" 来源
        @Expect(roundtripOk(wz, DateTimeFormat.RFC1123), true)
    }

    @TestCase
    func rfc850RoundtripRedPin(): Unit {
        let wz = DateTime.parse("2025-12-08T02:00:00Z")
        @Expect(roundtripOk(wz, DateTimeFormat.RFC850), true)
    }

    @TestCase
    func rfc822RoundtripRedPin(): Unit {
        let wz = DateTime.parse("2025-12-08T02:00:00Z")
        @Expect(roundtripOk(wz, DateTimeFormat.RFC822), true)
    }
}
