/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// (CJNATIVE) EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// (CJNATIVE) RUN-EXEC-PIPE-0: %run %run_opt %output %run_utest_opt %run_args 2>&1

/*
 * Test description:
 *      Regression coverage for Hub 1498 / issue 2857: embedded NUL must be
 *      rejected before reflection names cross a C-string boundary.
 */

import std.reflect.*

public class AuditBase {}

@Test
class ReflectNulNameRejectionTest {
    @TestCase
    func embeddedNulNamesAreRejected(): Unit {
        let nulType = String.fromUtf8([0x64, 0x65, 0x66, 0x61, 0x75, 0x6C, 0x74, 0x2E, 0x41, 0x75, 0x64,
            0x69, 0x74, 0x42, 0x61, 0x73, 0x65, 0x00, 0x6A, 0x75, 0x6E, 0x6B])
        @ExpectThrows[InfoNotFoundException](TypeInfo.get(nulType)).getOrThrow()
        @ExpectThrows[InfoNotFoundException](ClassTypeInfo.get(nulType)).getOrThrow()
        @ExpectThrows[InfoNotFoundException](TypeInfo.get("Array\0junk<Int64>")).getOrThrow()
        @ExpectThrows[InfoNotFoundException](TypeInfo.get("std.core.std.core.String")).getOrThrow()
        @ExpectThrows[InfoNotFoundException](PackageInfo.get("std.core\0safe")).getOrThrow()
        @Expect(TypeInfo.get("Array<Int64>").qualifiedName, "Array<Int64>")
        @Expect(PackageInfo.get("std.core").name, "core")
    }
}
