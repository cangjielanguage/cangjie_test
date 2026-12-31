// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan case1=3
// ASSERT: scan case2=3
// ASSERT: scan case3=42
// ASSERT: scan case4=20
// ASSERT: scan case5=3
// ASSERT: scan case6=3
// ASSERT: scan case7=42
// ASSERT: scan case8=3
// ASSERT: scan case9=20 20
// ASSERT: scan aliasB=3 20
// ASSERT: scan nested=3 4

type GA<T> = Int64
type W<T> = Int64
type Mi<T> = Int64
type B<T> = Int64
type ID<T> = T
type Wrap<T> = T
type V<T> = T
type W2<T> = T
type A<T> = T
type AliasB = A<UInt16>
type ChainA<T> = T
type ChainB<U> = ChainA<U>

main(): Int64 {
    let a1 = GA<Int64>(3)
    let a2 = W<Int64>(3.5)
    let a3: Int64 = Mi<Float64>(42)
    let a4 = B<Bool>(20)
    let a5: ID<Int64> = 3
    let a6 = ID<Int64>(3)
    let a7: Int64 = Wrap<Int64>(42)
    let a8 = V<Int64>(3.5)
    let a9: W2<Int64> = 20
    let a10 = W2<Int64>(20)
    let a11: AliasB = 3
    let a12 = AliasB(20)
    let a13 = ChainB<Int64>(3)
    let a14 = ChainB<UInt16>(4)
    println("case1=${a1}")
    println("case2=${a2}")
    println("case3=${a3}")
    println("case4=${a4}")
    println("case5=${a5}")
    println("case6=${a6}")
    println("case7=${a7}")
    println("case8=${a8}")
    println("case9=${a9} ${a10}")
    println("aliasB=${a11} ${a12}")
    println("nested=${a13} ${a14}")
    0
}
