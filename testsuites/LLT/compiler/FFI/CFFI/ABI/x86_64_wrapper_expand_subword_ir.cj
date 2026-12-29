// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (Linux and x86) EXEC-PIPE-0: %frontendCompiler %dump-ir --dump-to-screen %f -o %n.%middle 2>&1 | compare %f
// (Linux and x86) ASSERT: regex-begin define internal i64 @wrapper\.FClRN7default3BigEhstE\(i64 \(i64, i64, i8, i16, i16\)\* %[0-9]+, i64 %[0-9]+, i64 %[0-9]+, i8 %[0-9]+, i16 %[0-9]+, i16 %[0-9]+\)
// (Linux and x86) ASSERT: regex-after call i64 %[0-9]+\(i64 %[0-9]+, i64 %[0-9]+, i8 noundef zeroext %[0-9]+, i16 noundef signext %[0-9]+, i16 noundef zeroext %[0-9]+\)
// (Linux and x86) ASSERT: regex-begin define internal i64 @wrapper\.FClRN7default6SI64I8EbaE\(i64 \(i64, i8, i1, i8\)\* %[0-9]+, i64 %[0-9]+, i8 %[0-9]+, i1 %[0-9]+, i8 %[0-9]+\)
// (Linux and x86) ASSERT: regex-after call i64 %[0-9]+\(i64 %[0-9]+, i8 %[0-9]+, i1 noundef zeroext %[0-9]+, i8 noundef signext %[0-9]+\)
// (Linux and x86) ASSERT: regex-begin define internal i64 @wrapper\.FClRN7default3BigEaE\(i64 \(i64, i64, i8\)\* %[0-9]+, i64 %[0-9]+, i64 %[0-9]+, i8 %[0-9]+\)
// (Linux and x86) ASSERT: regex-after call i64 %[0-9]+\(i64 %[0-9]+, i64 %[0-9]+, i8 noundef signext %[0-9]+\)
// (Linux and x86) ASSERT: regex-begin define internal void @wrapper\.FCRN7default3S24ERN7default6SI64I8EaE\(%"record\.default:S24"\* sret\(%"record\.default:S24"\) %[0-9]+, void \(%"record\.default:S24"\*, i64, i8, i8\)\* %[0-9]+, i64 %[0-9]+, i8 %[0-9]+, i8 %[0-9]+\)
// (Linux and x86) ASSERT: regex-after call void %[0-9]+\(%"record\.default:S24"\* noalias sret\(%"record\.default:S24"\) %[0-9]+, i64 %[0-9]+, i8 %[0-9]+, i8 noundef signext %[0-9]+\)

@C
public struct Big {
    public var a: Int64 = 10
    public var b: Int64 = 20
}

@C
public struct SI64I8 {
    public var a: Int64 = 100
    public var b: Int8 = -7
}

@C
public struct S24 {
    public var x: Int64 = 1
    public var y: Int64 = 2
    public var z: Int64 = 3
}

unsafe func callBigI8(f: CFunc<(Big, Int8) -> Int64>): Int64 {
    f(Big(), Int8(-5))
}

unsafe func callSI64I8BoolI8(f: CFunc<(SI64I8, Bool, Int8) -> Int64>): Int64 {
    f(SI64I8(), true, Int8(-5))
}

unsafe func callBigSubwords(f: CFunc<(Big, UInt8, Int16, UInt16) -> Int64>): Int64 {
    f(Big(), UInt8(200), Int16(-300), UInt16(60000))
}

unsafe func callSretExpandSubword(f: CFunc<(SI64I8, Int8) -> S24>): S24 {
    f(SI64I8(), Int8(-5))
}

unsafe main() {
    let f1: CFunc<(Big, Int8) -> Int64> = {_: Big, _: Int8 => 0}
    let f2: CFunc<(SI64I8, Bool, Int8) -> Int64> = {_: SI64I8, _: Bool, _: Int8 => 0}
    let f3: CFunc<(Big, UInt8, Int16, UInt16) -> Int64> = {_: Big, _: UInt8, _: Int16, _: UInt16 => 0}
    let f4: CFunc<(SI64I8, Int8) -> S24> = {_: SI64I8, _: Int8 => S24()}
    println(callBigI8(f1))
    println(callSI64I8BoolI8(f2))
    println(callBigSubwords(f3))
    println(callSretExpandSubword(f4).x)
}
