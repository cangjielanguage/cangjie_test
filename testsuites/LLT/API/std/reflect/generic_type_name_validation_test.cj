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
 *      Test class TypeInfo
 *          Test generic type-name validation in TypeInfo.get.
 * Test API:
 *      public static func get(qualifiedName: String): TypeInfo
 */

import std.reflect.*

@Test
class TypeInfoGenericNameValidationTest {
    @TestCase
    func validGenericNamesRemainAccepted(): Unit {
        let nested = TypeInfo.get("Array<Array<Int64>>")
        @Expect(nested.qualifiedName, "Array<Array<Int64>>")
        @Expect(TypeInfo.get("Array<Int64> ").qualifiedName, "Array<Int64>")
        @Expect(TypeInfo.get("Array < Int64 >").qualifiedName, "Array<Int64>")
        @Expect(TypeInfo.get("Array< Int64 >").qualifiedName, "Array<Int64>")
    }

    @TestCase
    func trailingInputAfterClosedGenericArgumentListIsRejected(): Unit {
        @ExpectThrows[IllegalArgumentException](TypeInfo.get("Array<Int64>TrailingJunk")).getOrThrow()
        @ExpectThrows[IllegalArgumentException](TypeInfo.get("Array<Int64>xxxx")).getOrThrow()
        @ExpectThrows[IllegalArgumentException](TypeInfo.get("Array<Int64>>")).getOrThrow()
        @ExpectThrows[IllegalArgumentException](TypeInfo.get("Array<Int64>)")).getOrThrow()
        @ExpectThrows[IllegalArgumentException](TypeInfo.get("Array<Int64><Int64>")).getOrThrow()
    }

    @TestCase
    func unbalancedGenericDelimitersAreRejected(): Unit {
        @ExpectThrows[IllegalArgumentException](TypeInfo.get(">Array<Int64>")).getOrThrow()
        @ExpectThrows[IllegalArgumentException](TypeInfo.get(">X<Int64>")).getOrThrow()
        @ExpectThrows[IllegalArgumentException](TypeInfo.get("Array<Array<Int64>")).getOrThrow()
        @ExpectThrows[IllegalArgumentException](TypeInfo.get("X<Array<Int64>junk")).getOrThrow()
        @ExpectThrows[IllegalArgumentException](TypeInfo.get("X<Array<Int64>")).getOrThrow()
    }

    @TestCase
    func cachedCanonicalNamesStillResolve(): Unit {
        let fromName = TypeInfo.get("Array<Array<Int64>>")
        @Expect(TypeInfo.get("Array<Array<Int64>>"), fromName)
        @Expect(TypeInfo.get("Array<Array<Int64>>").qualifiedName, "Array<Array<Int64>>")
    }

    @TestCase
    func cfuncArrowNamesRemainValid(): Unit {
        let cf = TypeInfo.of<CFunc<(CPointer<Int8>) -> Unit>>()
        @Expect(cf.qualifiedName, "(CPointer<Int8>)->Unit")
        @Expect(TypeInfo.get(cf.qualifiedName), cf)
    }
}
