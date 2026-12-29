// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (Linux and x86) EXEC-PIPE-0: %frontendCompiler %dump-ir --dump-to-screen %f -o %n.%middle 2>&1 | compare %f
// (Linux and x86) ASSERT: regex-begin define internal i64 @wrapper\.FClRN7default13SPaddedDirectERN7default3S24EE\(i64 \(i8, %"record\.default:S24"\*\)\* %[0-9]+, i8 %[0-9]+, %"record\.default:S24"\* byval\(%"record\.default:S24"\) align 8 %[0-9]+\)
// (Linux and x86) ASSERT: regex-after call i64 %[0-9]+\(i8 %[0-9]+, %"record\.default:S24"\* byval\(%"record\.default:S24"\) %[0-9]+\)
// (Linux and x86) ASSERT: regex-begin define internal void @wrapper\.FCRN7default3S24ERN7default13SPaddedDirectERN7default3S24EE\(%"record\.default:S24"\* sret\(%"record\.default:S24"\) %[0-9]+, void \(%"record\.default:S24"\*, i8, %"record\.default:S24"\*\)\* %[0-9]+, i8 %[0-9]+, %"record\.default:S24"\* byval\(%"record\.default:S24"\) align 8 %[0-9]+\)
// (Linux and x86) ASSERT: regex-after call void %[0-9]+\(%"record\.default:S24"\* noalias sret\(%"record\.default:S24"\) %[0-9]+, i8 %[0-9]+, %"record\.default:S24"\* byval\(%"record\.default:S24"\) %[0-9]+\)
// (Linux and x86) ASSERT: regex-begin define internal i64 @wrapper\.FClRN7default6SEmptyERN7default3S24EaE\(i64 \(%"record\.default:S24"\*, i8\)\* %[0-9]+, %"record\.default:S24"\* byval\(%"record\.default:S24"\) align 8 %[0-9]+, i8 %[0-9]+\)
// (Linux and x86) ASSERT: regex-after call i64 %[0-9]+\(%"record\.default:S24"\* byval\(%"record\.default:S24"\) %[0-9]+, i8 noundef signext %[0-9]+\)
// (Linux and x86) ASSERT: regex-begin define internal i64 @wrapper\.FCllllllRN7default3S12EE\(i64 \(i64, i64, i64, i64, i64, %"record\.default:S12"\*\)\* %[0-9]+, i64 %[0-9]+, i64 %[0-9]+, i64 %[0-9]+, i64 %[0-9]+, i64 %[0-9]+, %"record\.default:S12"\* byval\(%"record\.default:S12"\) align 8 %[0-9]+\)
// (Linux and x86) ASSERT: regex-after call i64 %[0-9]+\(i64 %[0-9]+, i64 %[0-9]+, i64 %[0-9]+, i64 %[0-9]+, i64 %[0-9]+, %"record\.default:S12"\* byval\(%"record\.default:S12"\) %[0-9]+\)
// (Linux and x86) ASSERT: scan-not define internal i64 @wrapper.FClRN7default13SPaddedDirectERN7default3S24EE(i64 (i8, %"record.default:S24"*)* %0, i8 byval
// (Linux and x86) ASSERT: scan-not call i64 %0(i8 byval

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
func calleeSret(s: SPaddedDirect, big: S24): S24 {
    var r = S24()
    r.x = Int64(s.a) + big.x
    r
}

@C
func calleeSkipIndSubword(_: SEmpty, big: S24, c: Int8): Int64 {
    big.x + Int64(c)
}

foreign func get_spill_fn(): CFunc<(Int64, Int64, Int64, Int64, Int64, S12) -> Int64>

unsafe func invokeCorrupt(f: CFunc<(SPaddedDirect, S24) -> Int64>): Int64 {
    f(SPaddedDirect(), S24())
}

unsafe func invokeSret(f: CFunc<(SPaddedDirect, S24) -> S24>): S24 {
    f(SPaddedDirect(), S24())
}

unsafe func invokeSkipIndSubword(f: CFunc<(SEmpty, S24, Int8) -> Int64>): Int64 {
    f(SEmpty(), S24(), Int8(-5))
}

unsafe func invokeSpill(f: CFunc<(Int64, Int64, Int64, Int64, Int64, S12) -> Int64>): Int64 {
    f(1, 2, 3, 4, 5, S12())
}

unsafe main() {
    println(invokeCorrupt(callee))
    println(invokeSret(calleeSret).x)
    println(invokeSkipIndSubword(calleeSkipIndSubword))
    println(invokeSpill(get_spill_fn()))
}
