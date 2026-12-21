// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// Common CHIR is saved before canonicalization. After specific merging, each
// mut call must have exactly one writeback on each of its two exits.

// SEPARATE-FILE: common/common.cj
// EXEC: %compiler %cmp_opt -O0 --experimental --output-type=chir common/common.cj --output-dir=common
// EXEC: %chirDis common/cmp.chir
// EXEC: %python pick_defination.py cmp.chirtxt "Func @_CN3cmp6HolderIG_E3runHb" | compare raw.check
package cmp

public interface I {
    mut func bump(fail: Bool): Int64

    mut func twice(fail: Bool): Int64 {
        bump(false)
        bump(fail)
    }
}

public struct S <: I {
    public var n: Int64 = 0

    public mut func bump(fail: Bool): Int64 {
        n++
        if (fail) { throw Exception("stop") }
        n
    }
}

public class Holder<T> where T <: I {
    public var value: T
    public init(value: T) { this.value = value }

    public func run(fail: Bool): Int64 {
        value.bump(fail)
    }

    public func runCaught(fail: Bool): Int64 {
        try { value.bump(fail) + 100 } catch (_: Exception) { -7 }
    }
}

public common func platformValue(): Int64

// SEPARATE-FILE: raw.check
// ASSERT: scan-1 = Invoke(
// ASSERT: scan-not TryInvoke(
// ASSERT: scan-not StoreElementRef(

// SEPARATE-FILE: invoke.check
// ASSERT: scan-1 TryInvoke(
// ASSERT: scan-2 StoreElementRef(
// ASSERT: scan-1 RaiseException(
// ASSERT: scan-not = Invoke(
// ASSERT: scan-not TryApply(

// SEPARATE-FILE: existing_try.check
// ASSERT: scan-1 TryInvoke(
// ASSERT: scan-2 StoreElementRef(
// ASSERT: scan RaiseException(
// ASSERT: scan-not = Invoke(
// ASSERT: scan-not TryApply(

// SEPARATE-FILE: apply.check
// ASSERT: scan-1 TryApply(
// ASSERT: scan-2 StoreElementRef(
// ASSERT: scan-1 RaiseException(
// ASSERT: scan-not = Apply(
// ASSERT: scan-not TryInvoke(

// SEPARATE-FILE: runtime.check
// ASSERT: scan-full normal=1 thrown=1 caught=2 default=2 specific=7\n

// SEPARATE-FILE: specific/main.cj
// EXEC: %compiler %cmp_opt -O0 --experimental specific/main.cj --common-part-cjo=common/cmp.cjo --common-part-chir=common/cmp.chir --dump-chir -o %output
// EXEC: %python pick_defination.py %n\_CHIR/[0-9]*_Canonicalization.chirtxt "Func @_CN3cmp6HolderIG_E3runHb" | compare invoke.check
// EXEC: %python pick_defination.py %n\_CHIR/[0-9]*_Canonicalization.chirtxt "Func @_CN3cmp6HolderIG_E9runCaughtHb" | compare existing_try.check
// EXEC: %python pick_defination.py %n\_CHIR/[0-9]*_Canonicalization.chirtxt "Func @_CMN3cmp1I5twiceHb" | compare apply.check
// EXEC: %run %output | compare runtime.check
// EXEC: %compiler %cmp_opt -O2 --experimental --output-type=chir common/common.cj --output-dir=common
// EXEC: %chirDis common/cmp.chir
// EXEC: %python pick_defination.py cmp.chirtxt "Func @_CN3cmp6HolderIG_E3runHb" | compare raw.check
// EXEC: %compiler %cmp_opt -O2 --experimental specific/main.cj --common-part-cjo=common/cmp.cjo --common-part-chir=common/cmp.chir --dump-chir -o %output
// EXEC: %python pick_defination.py %n\_CHIR/[0-9]*_Canonicalization.chirtxt "Func @_CN3cmp6HolderIG_E3runHb" | compare invoke.check
// EXEC: %python pick_defination.py %n\_CHIR/[0-9]*_Canonicalization.chirtxt "Func @_CN3cmp6HolderIG_E9runCaughtHb" | compare existing_try.check
// EXEC: %python pick_defination.py %n\_CHIR/[0-9]*_Canonicalization.chirtxt "Func @_CMN3cmp1I5twiceHb" | compare apply.check
// EXEC: %run %output | compare runtime.check
package cmp

public specific func platformValue(): Int64 { 7 }

main(): Int64 {
    let normal = Holder(S())
    let result = normal.run(false)
    if (result != 1 || normal.value.n != 1) { return 1 }

    let thrown = Holder(S())
    var observed = false
    try { thrown.run(true) } catch (_: Exception) { observed = true }
    if (!observed || thrown.value.n != 1) { return 2 }

    let caught = Holder(S())
    if (caught.runCaught(false) != 101 || caught.value.n != 1) { return 3 }
    if (caught.runCaught(true) != -7 || caught.value.n != 2) { return 4 }

    var direct = S()
    try { direct.twice(true) } catch (_: Exception) {}
    if (direct.n != 2 || platformValue() != 7) { return 5 }
    var directNormal = S()
    if (directNormal.twice(false) != 2 || directNormal.n != 2) { return 6 }

    println("normal=${normal.value.n} thrown=${thrown.value.n} caught=${caught.value.n} default=${direct.n} specific=${platformValue()}")
    return 0
}
