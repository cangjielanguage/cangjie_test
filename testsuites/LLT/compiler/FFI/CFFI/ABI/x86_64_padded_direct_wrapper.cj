// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan corrupt=11
// ASSERT: scan skip=11
// ASSERT: scan ice=21
// ASSERT: scan sret=6,2,3
// ASSERT: scan pos=13
// ASSERT: scan single=5
// ASSERT: scan expand=12

@C
public struct SEmpty {
    public var z: VArray<Int64, $0> = []
}

@C
public struct SPaddedDirect {
    public var a: Int8 = 5
    public var z: VArray<Int64, $0> = []
}

@C
public struct S24 {
    public var x: Int64 = 1
    public var y: Int64 = 2
    public var z: Int64 = 3
}

@C
public struct S12 {
    public var a: Int32 = 1
    public var b: Int32 = 2
    public var c: Int8 = 3
}

@C
func callee(s: SPaddedDirect, big: S24): Int64 {
    Int64(s.a) + big.x + big.y + big.z
}

@C
func calleeSkip(_: SEmpty, s: SPaddedDirect, big: S24): Int64 {
    Int64(s.a) + big.x + big.y + big.z
}

@C
func calleeIce(s1: SPaddedDirect, s2: SPaddedDirect, s3: SPaddedDirect, big: S24): Int64 {
    Int64(s1.a) + Int64(s2.a) + Int64(s3.a) + big.x + big.y + big.z
}

@C
func calleeSret(s: SPaddedDirect, big: S24): S24 {
    var r = S24()
    r.x = Int64(s.a) + big.x
    r.y = big.y
    r.z = big.z
    r
}

@C
func calleePos(n: Int64, s: SPaddedDirect, big: S24): Int64 {
    n + Int64(s.a) + big.x + big.y + big.z
}

@C
func calleeSingle(s: SPaddedDirect): Int64 {
    Int64(s.a)
}

@C
func calleeExpand(s: S12, big: S24): Int64 {
    Int64(s.a) + Int64(s.b) + Int64(s.c) + big.x + big.y + big.z
}

unsafe func invokeCorrupt(f: CFunc<(SPaddedDirect, S24) -> Int64>): Int64 {
    f(SPaddedDirect(), S24())
}

unsafe func invokeSkip(f: CFunc<(SEmpty, SPaddedDirect, S24) -> Int64>): Int64 {
    f(SEmpty(), SPaddedDirect(), S24())
}

unsafe func invokeIce(f: CFunc<(SPaddedDirect, SPaddedDirect, SPaddedDirect, S24) -> Int64>): Int64 {
    f(SPaddedDirect(), SPaddedDirect(), SPaddedDirect(), S24())
}

unsafe func invokeSret(f: CFunc<(SPaddedDirect, S24) -> S24>): S24 {
    f(SPaddedDirect(), S24())
}

unsafe func invokePos(f: CFunc<(Int64, SPaddedDirect, S24) -> Int64>): Int64 {
    f(2, SPaddedDirect(), S24())
}

unsafe func invokeSingle(f: CFunc<(SPaddedDirect) -> Int64>): Int64 {
    f(SPaddedDirect())
}

unsafe func invokeExpand(f: CFunc<(S12, S24) -> Int64>): Int64 {
    f(S12(), S24())
}

unsafe main() {
    println("corrupt=${invokeCorrupt(callee)}")
    println("skip=${invokeSkip(calleeSkip)}")
    println("ice=${invokeIce(calleeIce)}")
    let r = invokeSret(calleeSret)
    println("sret=${r.x},${r.y},${r.z}")
    println("pos=${invokePos(calleePos)}")
    println("single=${invokeSingle(calleeSingle)}")
    println("expand=${invokeExpand(calleeExpand)}")
}
