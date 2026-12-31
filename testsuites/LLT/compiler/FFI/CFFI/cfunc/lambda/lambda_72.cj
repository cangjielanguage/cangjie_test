// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE: %run %output 2>&1 | compare %f
// ASSERT: scan r=false,true,false,42,22

@C
func intPtrToUnitPtr(p: CPointer<Int32>): CPointer<Unit> {
    CPointer<Unit>(p)
}

class PtrHolder<T> where T <: CType {
    func readSafe(p: CPointer<T>): Bool {
        if (p.isNull()) {
            return false
        }
        unsafe {
            let _ = p.read()
        }
        true
    }

    func passNestedPtr(pp: CPointer<CPointer<T>>): Bool {
        !pp.isNull()
    }

    func castAndCall(raw: CPointer<Unit>, p: CPointer<Int32>): CPointer<Unit> {
        let cb = CFunc<(CPointer<Int32>) -> CPointer<Unit>>(raw)
        unsafe { cb(p) }
    }
}

interface P {
    static func nonGenericStatic(): Int64 { 2 }
}

interface Base<U> {
    static func concreteStatic(): Int64 { 3 }
}

class D<T> <: Base<Int64> & P {
    static var c: Int64 = 5

    static func make(): CFunc<() -> Int64> {
        { =>
            func local<U>(x: U): U { x }
            nonGenericStatic() + concreteStatic() + D<T>.c + c + local(7)
        }
    }
}

func checkPtrHolder(): (Bool, Bool, Bool, Int32) {
    let holder = PtrHolder<Int32>()
    let nullRead = holder.readSafe(CPointer<Int32>())
    let nullNested = holder.passNestedPtr(CPointer<CPointer<Int32>>())
    let p = unsafe { LibC.malloc<Int32>(count: 1) }
    if (p.isNull()) {
        return (nullRead, false, nullNested, 0)
    }
    unsafe { p.write(42) }
    let validRead = holder.readSafe(p)
    let raw = CPointer<Unit>(intPtrToUnitPtr)
    let out = holder.castAndCall(raw, p)
    let roundTrip = unsafe { CPointer<Int32>(out).read() }
    unsafe { LibC.free(p) }
    (nullRead, validRead, nullNested, roundTrip)
}

main(): Int64 {
    let (nullRead, validRead, nullNested, roundTrip) = checkPtrHolder()
    let f = D<Int64>.make()
    let sum = unsafe { f() }
    println("r=${nullRead},${validRead},${nullNested},${roundTrip},${sum}")
    if (nullRead) {
        return 1
    }
    if (!validRead) {
        return 1
    }
    if (nullNested) {
        return 1
    }
    if (roundTrip != 42) {
        return 1
    }
    if (sum != 22) {
        return 1
    }
    0
}
