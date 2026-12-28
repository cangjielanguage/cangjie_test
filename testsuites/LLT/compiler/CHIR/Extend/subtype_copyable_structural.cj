// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt %local %f -o %n.o0
// RUN-EXEC: %run %run_opt %n.o0
// EXEC: %compiler %cmp_opt %local %f %enableO2 -o %n.o2
// RUN-EXEC: %run %run_opt %n.o2

class Holder<T> {}
interface Value { func value(): Int64 }
struct Payload<T> {
    let item: T
    init(item: T) { this.item = item }
}

extend<T> Payload<T> <: Copyable where T <: Copyable {}

extend<R> Holder<R> <: Value where R <: Copyable {
    public func value(): Int64 { 37 }
}

// Check statically established Copyable bounds, including structural implementations
// that have no explicit nominal interface declaration on the argument type.
func read<T>(value: Holder<T>): Int64 where T <: Copyable { value.value() }

main(): Int64 {
    if (read(Holder<Int64>()) != 37) { return 1 }
    if (read(Holder<(Int64, Bool)>()) != 37) { return 2 }
    if (read(Holder<VArray<Int64, $2>>()) != 37) { return 3 }
    if (read(Holder<Payload<Int64>>()) != 37) { return 4 }
    return 0
}
