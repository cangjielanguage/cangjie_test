/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt --experimental %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.unittest.*
import std.unittest.testmacro.*

func probeS(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    } catch (e: Error) {
        return "ERROR ${e.toString()}"
    }
}

@Test
class TestExceptionFamilyMatrix {
    @TestCase
    func messageConstructors(): Unit {
        let msgs: Array<Exception> = [
            IllegalFormatException("m0"),
            IncompatiblePackageException("m1"),
            ExternConversionException("m2"),
            ExternFunctionAccessException("m3"),
            ExternFunctionCallException("m4"),
            ExternIndexedAccessException("m5"),
            ExternMemberAccessException("m6"),
            ForeignRuntimeException("m7"),
            TimeoutException("m8"),
            UnimplementedException("m9"),
            UnsupportedException("m10"),
        ]
        let wants = ["m0", "m1", "m2", "m3", "m4", "m5", "m6", "m7", "m8", "m9", "m10"]
        for (i in 0..msgs.size) {
            @Expect(msgs[i].message, wants[i])
        }
    }

    @TestCase
    func defaultConstructors(): Unit {
        let defs: Array<Exception> = [
            IllegalFormatException(),
            IncompatiblePackageException(),
            ExternConversionException(),
            ExternFunctionAccessException(),
            ExternFunctionCallException(),
            ExternIndexedAccessException(),
            ExternMemberAccessException(),
            ForeignRuntimeException(),
            TimeoutException(),
            UnsupportedException(),
        ]
        for (i in 0..defs.size) {
            @Expect(defs[i].message, "")
        }
        @Expect(UnimplementedException().message, "UnimplementedException")
    }

    @TestCase
    func typedCatches(): Unit {
        try {
            throw TimeoutException("t1")
        } catch (e: TimeoutException) {
            @Expect(e.message, "t1")
        }
        try {
            throw ForeignRuntimeException("fr1")
        } catch (e: ForeignRuntimeException) {
            @Expect(e.message, "fr1")
        }
        try {
            throw IllegalFormatException("if1")
        } catch (e: IllegalFormatException) {
            @Expect(e.message, "if1")
        }
        try {
            throw UnsupportedException("us1")
        } catch (e: UnsupportedException) {
            @Expect(e.message, "us1")
        }
    }

    @TestCase
    func unimplementedException(): Unit {
        let ue = UnimplementedException("u9")
        @Expect(ue.message, "u9")
        @Expect(ue.toString().contains("UnimplementedException"), true)
        @Expect(probeS({ => throw UnimplementedException("u0") }).contains("u0"), true)
    }

    @TestCase
    func stackTraceElementFields(): Unit {
        let st = StackTraceElement("Cls", "method", "f.cj", 42)
        @Expect(st.declaringClass, "Cls")
        @Expect(st.methodName, "method")
        @Expect(st.fileName, "f.cj")
        @Expect(st.lineNumber, 42)
        @Expect(st.toString().contains("Cls") && st.toString().contains("f.cj"), true)
    }

    @TestCase
    func errorStackTraceMessage(): Unit {
        func r(n: Int64): Int64 {
            return r(n + 1)
        }
        try {
            let _ = r(0)
            @Expect(false, true)
        } catch (e: StackOverflowError) {
            let m = e.getStackTraceMessage()
            @Expect(m.size >= 0, true)
            @Expect(e.message.size >= 0, true)
        }
    }
}
