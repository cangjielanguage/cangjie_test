// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %frontendCompiler %typecheck %noColor %f 2>&1 | compare %f
// ASSERT: scan-1 parameter type of CFunc must be a concrete CType without generic parameters
// ASSERT: scan-1 must meet 'CType' constraint
// ASSERT: scan-1 cannot be of type 'CString'

@C
func f(p: CPointer<CString>): Unit {
    unsafe { println(p.isNull()) }
}

func runInout<T>(cb: CFunc<(CPointer<T>) -> Unit>, v: T): T where T <: CType {
    var x = v
    unsafe { cb(inout x) }
    return x
}

main() {
    unsafe {
        var cs = LibC.mallocCString("abc")
        let fp: CFunc<(CPointer<CString>) -> Unit> = f
        fp(inout cs)
        LibC.free(cs)
    }
    let inc: CFunc<(CPointer<Int64>) -> Unit> = { p => unsafe { p.write(p.read() + 1) } }
    println(runInout<Int64>(inc, 41))
}
