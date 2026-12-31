// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Issue #1819: devirtualization must specialize mut methods and retain member
// ownership, including when only the declaring type supplies generic arguments.
// DEPENDENCE: check_specialized_members.py
// EXEC: %compiler %cmp_opt -O0 -Woff unused %f -o %output
// RUN-EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug -Woff unused %f
// EXEC: %python check_specialized_members.py default_CHIR
// RUN-EXEC-PIPE-0: %run main

interface Mutator {
    mut func bump(): Int64
}

struct Counter<T> <: Mutator {
    var value: Int64
    let tag: T
    init(value: Int64, tag: T) { this.value = value; this.tag = tag }
    public mut func bump(): Int64 {
        value += 1
        value
    }
}

interface Reader {
    func read(): Int64
}

interface ValueReader {
    func readValue(): Int64
}

struct ValueHolder<T> <: ValueReader {
    let value: Int64
    let tag: T
    init(value: Int64, tag: T) { this.value = value; this.tag = tag }
    public func readValue(): Int64 { value }
}

open class Holder<T> <: Reader {
    let value: Int64
    let tag: T
    init(value: Int64, tag: T) { this.value = value; this.tag = tag }
    public open func read(): Int64 { value }
}

func update(): Int64 {
    var counter: Mutator = Counter<Int64>(1, 9)
    let first = counter.bump()
    let second = counter.bump()
    first * 10 + second
}

func readHolder(): Int64 {
    let reader: Reader = Holder<String>(7, "tag")
    reader.read()
}

func readValueHolder(): Int64 {
    let reader: ValueReader = ValueHolder<String>(8, "value tag")
    reader.readValue()
}

main(): Int64 {
    if (update() != 23 || readHolder() != 7 || readValueHolder() != 8) { return 1 }
    return 0
}
