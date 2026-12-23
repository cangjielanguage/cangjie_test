// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// `inout` can only be used when calling a `CFunc`, also through a function value.
foreign func memset(p: CPointer<Int32>, c: Int32, n: UIntNative): CPointer<Int32>

func g(p: CPointer<Int32>): Unit {}

class Holder {
    let cb: (CPointer<Int32>) -> Unit
    init(cb: (CPointer<Int32>) -> Unit) {
        this.cb = cb
    }
}

func viaParam(cb: (CPointer<Int32>) -> Unit): Unit {
    var y: Int32 = 20
    cb(inout y)
}

// Passing a VArray to a non-CFunc function value is an ordinary by-value call.
func arrayByValue(a: VArray<Int64, $3>): Int64 {
    a[0]
}

main() {
    var x: Int32 = 10
    let fn: (CPointer<Int32>) -> Unit = g
    fn(inout x)
    let holder = Holder(g)
    holder.cb(inout x)
    let cl = {p: CPointer<Int32> => ()}
    cl(inout x)
    viaParam(g)
    let cf: CFunc<(CPointer<Int32>, Int32, UIntNative) -> CPointer<Int32>> = memset
    unsafe { cf(inout x, 0, 4) }
    let fv: (VArray<Int64, $3>) -> Int64 = arrayByValue
    let arr: VArray<Int64, $3> = [1, 2, 3]
    let ra = fv(arr)
    return
}

// ASSERT: scan 'inout' can only be used in a 'CFunc' calling
// ASSERT: scan inout_func_value.cj:23:8
// ASSERT: scan inout_func_value.cj:34:8
// ASSERT: scan inout_func_value.cj:36:15
// ASSERT: scan inout_func_value.cj:38:8
// ASSERT: scan 4 errors generated
