// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %frontendCompiler %typecheck %noColor %f 2>&1 | compare %f
// ASSERT: scan-2 parameter type of CFunc must be a concrete CType without generic parameters
// ASSERT: scan-1 return type of CFunc must be a concrete CType without generic parameters

func mkCb<T>(): CFunc<(CPointer<T>) -> CPointer<T>> where T <: CType {
    return { p: CPointer<T> => p }
}

func run<T>(cb: CFunc<(CPointer<T>) -> Int64>, p: CPointer<T>): Int64 where T <: CType {
    unsafe { return cb(p) }
}

main(): Unit {}
