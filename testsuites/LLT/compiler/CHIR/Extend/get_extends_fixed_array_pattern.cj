// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %n.o0
// RUN-EXEC: %run %run_opt %n.o0
// EXEC: %compiler %cmp_opt %f %enableO2 -o %n.o2
// RUN-EXEC: %run %run_opt %n.o2

// The extension bitmap in each concrete Holder TypeInfo must use the complete
// array pattern, including length. Runtime interface queries trust this bitmap.
class Holder<T> {}
interface PairSize { func pairSize(): Int64 }
interface NestedPairSize { func nestedPairSize(): Int64 }

extend Holder<VArray<Int64, $2>> <: PairSize {
    public func pairSize(): Int64 { 2 }
}

extend Holder<(VArray<Int64, $2>, Bool)> <: NestedPairSize {
    public func nestedPairSize(): Int64 { 21 }
}

func pairSize(value: Holder<VArray<Int64, $2>>): Int64 {
    value.pairSize()
}

func hasPairSize(value: Any): Bool { value is PairSize }

func readPairSize(value: Any): Int64 {
    match (value as PairSize) {
        case Some(pair) => pair.pairSize()
        case None => -1
    }
}

func readNestedPairSize(value: Any): Int64 {
    match (value as NestedPairSize) {
        case Some(pair) => pair.nestedPairSize()
        case None => -1
    }
}

main(): Int64 {
    if (pairSize(Holder<VArray<Int64, $2>>()) != 2) { return 1 }
    if (hasPairSize(Holder<VArray<Bool, $2>>())) { return 2 }
    if (!hasPairSize(Holder<VArray<Int64, $2>>())) { return 3 }
    if (hasPairSize(Holder<VArray<Int64, $3>>())) { return 4 }
    if (hasPairSize(Holder<Int64>())) { return 5 }
    if (readPairSize(Holder<VArray<Int64, $2>>()) != 2) { return 6 }
    if (readPairSize(Holder<VArray<Int64, $3>>()) != -1) { return 7 }
    if (hasPairSize(Holder<VArray<Int64, $0>>())) { return 8 }
    // 65538 and 2 have the same low 16 bits. Match the full length rather than
    // relying on the runtime TypeInfo's truncated field-count representation.
    if (hasPairSize(Holder<VArray<Int64, $65538>>())) { return 9 }
    if (readNestedPairSize(Holder<(VArray<Int64, $2>, Bool)>()) != 21) { return 10 }
    if (readNestedPairSize(Holder<(VArray<Int64, $3>, Bool)>()) != -1) { return 11 }
    if (readNestedPairSize(Holder<(VArray<Int64, $2>, Int64)>()) != -1) { return 12 }
    return 0
}
