// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %output

interface GeneralIdentity<T> {
    func general(value: T): T { value }
}

interface NestedIdentity<T> {
    func nested(value: T): T { value }
}

extend<T> CPointer<T> <: GeneralIdentity<T> {}
extend<T> CPointer<CPointer<T>> <: NestedIdentity<T> where T <: CType {
    public func direct(value: T): T { value }
}

main(): Int64 {
    let pointer = CPointer<CPointer<Int64>>()
    if (pointer.nested(42) != 42 || pointer.direct(7) != 7) { return 1 }
    let nested = pointer.nested
    if (nested(9) != 9) { return 2 }
    if (!pointer.general(CPointer<Int64>()).isNull()) { return 3 }
    if (CPointer<Int64>().general(11) != 11) { return 4 }
    if (CPointer<CPointer<Float64>>().nested(1.5) != 1.5) { return 5 }
    return 0
}
