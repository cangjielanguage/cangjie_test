// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

main() {
    let p = CPointer<UInt8>()
    let x: Int64 = CFunc<(Int64) -> Int64>(p)
    let f: CFunc<(Int64) -> Int64> = CFunc<(Int64) -> Unit>(p)
    let g: CFunc<(Int64) -> Int64> = CFunc<(Int32) -> Int64>(p)
    let h: CFunc<() -> Int64> = CFunc<(Int64) -> Int64>(p)
}

// ASSERT: scan-4 error: mismatched types
// ASSERT: scan-1 expected 'Int64', found 'CFunc<(Int64) -> Int64>'
// ASSERT: scan-1 expected 'CFunc<(Int64) -> Int64>', found 'CFunc<(Int64) -> Unit>'
// ASSERT: scan-1 expected 'CFunc<(Int64) -> Int64>', found 'CFunc<(Int32) -> Int64>'
// ASSERT: scan-1 expected 'CFunc<() -> Int64>', found 'CFunc<(Int64) -> Int64>'
// ASSERT: scan-1 4 errors generated
