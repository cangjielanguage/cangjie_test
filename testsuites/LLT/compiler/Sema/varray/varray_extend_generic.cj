// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: varray_extend_generic.pkg.cj
// EXEC: %compiler %cmp_opt -O0 %f varray_extend_generic.pkg.cj -o %output
// EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -O2 %f varray_extend_generic.pkg.cj -o %output
// EXEC: %run %run_opt %output %run_args

package varray_generic_extension

main(): Int64 {
    let v = VArray<CPointer<Int64>, $2>(repeat: CPointer<Int64>())
    if (v.get() != 7 || v.echo(17) != 17 || v.signedTag() != 11) { return 1 }
    let unsigned = VArray<CPointer<UInt64>, $2>(repeat: CPointer<UInt64>())
    if (unsigned.get() != 7 || unsigned.echo(19u64) != 19u64 || unsigned.unsignedTag() != 13) { return 1 }
    let longer = VArray<CPointer<Int64>, $3>(repeat: CPointer<Int64>())
    if (longer.get() != 9) { return 1 }
    let nested = VArray<CPointer<CPointer<Int64>>, $2>(repeat: CPointer<CPointer<Int64>>())
    if (nested.get() != 7 || nested.nested(23) != 23) { return 1 }
    let arrays = VArray<VArray<CPointer<Int64>, $2>, $3>(repeat: v)
    if (arrays.nestedArray(29) != 29) { return 1 }
    let boxes = VArray<Box<Int64>, $2>(repeat: Box<Int64>())
    if (boxes.boxed(31) != 31) { return 1 }
    0
}
