// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O0 -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -O1 -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -O2 -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -Os -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -Oz -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt -O1 --fchir-constant-propagation -Woff unused %n.cj -o %output
// EXEC-PIPE-0: %run %output

var flag = true
var otherFlag = false
class Forward {
    public static let value: Int64
    static init() {
        if (flag) { value = 1 } else { value = 2 }
    }
}
class Reverse {
    public static let value: Int64
    static init() {
        if (flag) { value = 2 } else { value = 1 }
    }
}
class FalseBranch {
    public static let value: Int64
    static init() {
        if (otherFlag) { value = 1 } else { value = 2 }
    }
}
class TupleBranch {
    public static let value: (Int64, Int64)
    static init() {
        if (flag) { value = (1, 11) } else { value = (2, 22) }
    }
}
struct Record {
    public let value: Int64
    public init(value: Int64) { this.value = value }
}
class StructBranch {
    public static let value: Record
    static init() {
        if (flag) { value = Record(31) } else { value = Record(42) }
    }
}
class MultipleStores {
    public static let first: Int64
    public static let second: Int64
    static init() {
        if (flag) { first = 3; second = 4 } else { first = 5; second = 6 }
    }
}
class Chained {
    public static let first: Int64
    public static let second: Int64
    public static let pair: (Int64, Int64)
    static init() {
        if (otherFlag) { first = 100 } else { first = 200 }
        second = first + 1
        pair = (first, second)
    }
}
class ArrayBranch {
    public static let value: Array<Int64>
    static init() {
        if (flag) { value = [10, 20] } else { value = [30, 40, 50] }
    }
}
var unknownValue = 99
func makeUnknownPair(): (Int64, Int64) { (unknownValue, unknownValue + 1) }
class UnknownBranch {
    public static let value: (Int64, Int64)
    static init() {
        if (flag) { value = makeUnknownPair() } else { value = (41, 42) }
    }
}
open class Parent {}
class First <: Parent {}
class Second <: Parent {}
class ReferenceBranch {
    public static let value: Parent
    static init() {
        if (flag) { value = First() } else { value = Second() }
    }
}
main(): Int64 {
    if (Forward.value != 1) { return 1 }
    if (Reverse.value != 2) { return 2 }
    if (FalseBranch.value != 2) { return 3 }
    if (TupleBranch.value[0] != 1 || TupleBranch.value[1] != 11) { return 4 }
    if (StructBranch.value.value != 31) { return 5 }
    if (MultipleStores.first != 3 || MultipleStores.second != 4) { return 6 }
    if (Chained.first != 200 || Chained.second != 201) { return 7 }
    if (Chained.pair[0] != 200 || Chained.pair[1] != 201) { return 8 }
    if (ArrayBranch.value.size != 2 || ArrayBranch.value[0] != 10) { return 9 }
    if (UnknownBranch.value[0] != 99 || UnknownBranch.value[1] != 100) { return 10 }
    if (!(ReferenceBranch.value is First) || ReferenceBranch.value is Second) { return 11 }
    return 0
}
