// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan compound: .g toExtern toExtern get=1 set=1:15
// ASSERT: scan increment: .g toExtern toExtern get=1 set=1:11
// ASSERT: scan chain: .g .h toExtern toExtern get=2 set=2:19

// In c[i] op= v, the index i is evaluated once, also when it is a dynamic operation of one runtime that is implicitly
// converted to Extern<T> of another runtime for the subscript operators. The getter and the setter receive the same
// index, which each of them converts. Every member access returns a new index, so evaluating i twice would give the
// getter and the setter different indices.

var reads = 0

class SourceRT <: ForeignRuntime<SourceRT> {
    public static func memberAccess(e: Extern<SourceRT>, field: String): Extern<SourceRT> {
        print(" ." + field)
        reads++
        Extern<SourceRT>(reads)
    }

    public static func indexedAccess(e: Extern<SourceRT>, index: Any): Extern<SourceRT> {
        throw ExternIndexedAccessException()
    }

    public static func memberUpdate(e: Extern<SourceRT>, field: String, value: Any): Unit {
        throw ExternMemberAccessException(field)
    }

    public static func indexedUpdate(e: Extern<SourceRT>, index: Any, value: Any): Unit {
        throw ExternIndexedAccessException()
    }

    public static func functionCall(e: Extern<SourceRT>, args: Array<Any>): Extern<SourceRT> {
        throw ExternFunctionCallException()
    }

    public static func fromExtern<R>(e: Extern<SourceRT>): R {
        (Extern<SourceRT>.getPayload(e) as R).getOrThrow()
    }

    public static func toExtern<R>(value: R): Extern<SourceRT> {
        Extern<SourceRT>(value)
    }
}

class IndexRT <: ForeignRuntime<IndexRT> {
    public static func memberAccess(e: Extern<IndexRT>, field: String): Extern<IndexRT> {
        throw ExternMemberAccessException(field)
    }

    public static func indexedAccess(e: Extern<IndexRT>, index: Any): Extern<IndexRT> {
        throw ExternIndexedAccessException()
    }

    public static func memberUpdate(e: Extern<IndexRT>, field: String, value: Any): Unit {
        throw ExternMemberAccessException(field)
    }

    public static func indexedUpdate(e: Extern<IndexRT>, index: Any, value: Any): Unit {
        throw ExternIndexedAccessException()
    }

    public static func functionCall(e: Extern<IndexRT>, args: Array<Any>): Extern<IndexRT> {
        throw ExternFunctionCallException()
    }

    public static func fromExtern<R>(e: Extern<IndexRT>): R {
        (Extern<IndexRT>.getPayload(e) as R).getOrThrow()
    }

    public static func toExtern<R>(value: R): Extern<IndexRT> {
        print(" toExtern")
        Extern<IndexRT>(value)
    }
}

// The cell at index k holds the value 10 * k.
class Box {
    func key(index: Extern<IndexRT>): Int64 {
        SourceRT.fromExtern<Int64>(IndexRT.fromExtern<Extern<SourceRT>>(index))
    }

    operator func [](index: Extern<IndexRT>): Int64 {
        let k = key(index)
        print(" get=${k}")
        10 * k
    }

    operator func [](index: Extern<IndexRT>, value!: Int64): Unit {
        print(" set=${key(index)}:${value}")
    }
}

main() {
    let b = Box()
    let e = Extern<SourceRT>(())
    print("compound:")
    reads = 0
    b[e.g] += 5
    println()
    print("increment:")
    reads = 0
    b[e.g]++
    println()
    print("chain:")
    reads = 0
    b[e.g.h] -= 1
    println()
    0
}
