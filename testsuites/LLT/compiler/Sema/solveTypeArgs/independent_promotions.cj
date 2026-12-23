// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output | compare %f

interface J<T> {}
interface I1<T> <: J<T> {}
interface I2<T> <: J<T> {}
class C <: I1<Int64> & I2<Bool> {}

func never(): Nothing { throw Exception("e") }

func infer<A0, B0, A1, B1, A2, B2, A3, B3, A4, B4, A5, B5, A6, B6, A7, B7, A8, B8, A9, B9,
    A10, B10, A11, B11, A12, B12, A13, B13, A14, B14, A15, B15, A16, B16, A17, B17, A18, B18, A19, B19>(
    a0: A0, b0: B0, a1: A1, b1: B1, a2: A2, b2: B2, a3: A3, b3: B3,
    a4: A4, b4: B4, a5: A5, b5: B5, a6: A6, b6: B6, a7: A7, b7: B7,
    a8: A8, b8: B8, a9: A9, b9: B9, a10: A10, b10: B10, a11: A11, b11: B11,
    a12: A12, b12: B12, a13: A13, b13: B13, a14: A14, b14: B14, a15: A15, b15: B15,
    a16: A16, b16: B16, a17: A17, b17: B17, a18: A18, b18: B18, a19: A19, b19: B19): (
    B0, B1, B2, B3, B4, B5, B6, B7, B8, B9, B10, B11, B12, B13, B14, B15, B16, B17, B18, B19) where
    A0 <: J<B0>, A1 <: J<B1>, A2 <: J<B2>, A3 <: J<B3>, A4 <: J<B4>,
    A5 <: J<B5>, A6 <: J<B6>, A7 <: J<B7>, A8 <: J<B8>, A9 <: J<B9>,
    A10 <: J<B10>, A11 <: J<B11>, A12 <: J<B12>, A13 <: J<B13>, A14 <: J<B14>,
    A15 <: J<B15>, A16 <: J<B16>, A17 <: J<B17>, A18 <: J<B18>, A19 <: J<B19> {
    (b0, b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11, b12, b13, b14, b15, b16, b17, b18, b19)
}

func nested<A, B, X, Y>(a: A, x: X): (B, (Y, B)) where A <: J<B>, X <: J<Y> {
    never()
}

func checkIndependentBounds() {
    let _: (Int64, (Bool, Int64)) = nested(C(), C())
    infer(C(), never(), C(), never(), C(), never(), C(), never(), C(), never(),
        C(), never(), C(), never(), C(), never(), C(), never(), C(), never(),
        C(), never(), C(), never(), C(), never(), C(), never(), C(), never(),
        C(), never(), C(), never(), C(), never(), C(), never(), C(), never())
}

func select<A, B, X, Y>(a: A, x: X, b: B, y: Y): Y where A <: J<B>, X <: J<Y> {
    y
}

main() {
    let n: Int64 = 3
    let r: Bool = select(C(), C(), n, true)
    println(r)
    let result: (Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64,
        Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int64) = infer(
        C(), 1, C(), 1, C(), 1, C(), 1, C(), 1, C(), 1, C(), 1, C(), 1, C(), 1, C(), 1,
        C(), 1, C(), 1, C(), 1, C(), 1, C(), 1, C(), 1, C(), 1, C(), 1, C(), 1, C(), 1)
    println(result[0])
}

// ASSERT: scan-begin true
// ASSERT: scan-next 1
