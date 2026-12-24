/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1738
// Closure in struct constructor capturing interface default method/property
// used to miss the illegal 'this' capture diagnostic and hit LLVM ICE at -O0/-O1.
// EXEC-1: %compiler %cmp_opt %f -o %output 2>&1
// ASSERT: scan 'this' is not allowed to be captured in constructor of struct

interface I1 { func g(): Unit {} }
struct S1 <: I1 {
    public init() { let h = { => g() }; h() }
}

interface I2 { prop p: Int64 { get() { 0 } } }
struct S2 <: I2 {
    public init() { let h = { => println(p) }; h() }
}

interface I3 { mut prop p: Int64 { get() { 0 } set(v) {} } }
struct S3 <: I3 {
    public init() { let h = { => println(p) }; h() }
}

main(): Int64 {
    var s1 = S1()
    var s2 = S2()
    var s3 = S3()
    0
}
