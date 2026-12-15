// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

foreign func cfoo(a: VArray<Unit, $3>): Unit
@C
struct S { var a = VArray<Unit, $2>(repeat: ()) }
func requireCType<T>() where T <: CType {}

main(): Int64 {
    requireCType<VArray<Unit, $3>>()
    0
}
