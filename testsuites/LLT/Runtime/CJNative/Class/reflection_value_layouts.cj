// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan primitive pair: 1, 2.000000
// ASSERT: scan reference pair: 3, 4
// ASSERT: scan tagged choice: Second(42)
// ASSERT: scan enum, option, tuple: 5, 6, 15
// ASSERT: scan empty values: true, true, true
// ASSERT: scan fixed arrays: 11, 11, 13
// ASSERT: scan fixed arrays: 12, 12, 14
// ASSERT: scan tuple field: 15, 16
// ASSERT: scan enum field: Second(17), Second(17)
// ASSERT: scan-not An exception has occurred

import std.reflect.*

class Leaf {
    Leaf(let value: Int64) {}
}

struct PrimitivePair {
    PrimitivePair(let first: Int64, let second: Float64) {}
}

struct ReferencePair {
    ReferencePair(let leaf: Leaf, let value: Int64) {}
}

struct EmptyValue {}

enum EmptyChoice {
    First | Second
}

enum TaggedChoice {
    First | Second(Int64)
}

enum NumberChoice {
    Integer(Int64) | Decimal(Float64)
}

class ReflectionTarget {
    public let values: VArray<Int64, $2> = [11, 12]
    public static let shared: VArray<Int64, $2> = [13, 14]
    public var empty = EmptyValue()
    public static var sharedEmpty = EmptyValue()
    public var pair = (15, Leaf(16))
    public static var choice = TaggedChoice.First

    public func probe(_: Unit, _: EmptyChoice, empty: EmptyValue, choice: NumberChoice, option: Option<Leaf>,
        tuple: (Int64, Leaf)): EmptyValue {
        let number = match (choice) {
            case Integer(value) => value
            case Decimal(value) => Int64(value)
        }
        println("enum, option, tuple: ${number}, ${option.getOrThrow().value}, ${tuple[0] + tuple[1].value}")
        empty
    }

    public func roundTrip(value: TaggedChoice): TaggedChoice { value }
    public func roundTrip(value: PrimitivePair): PrimitivePair { value }
    public func roundTrip(value: ReferencePair): ReferencePair { value }
    public func fixedArrayResult(): VArray<Int64, $2> { values }
}

func roundTrip<T>(target: ReflectionTarget, info: ClassTypeInfo, value: T): T {
    let method = info.getInstanceFunction("roundTrip", TypeInfo.of<T>())
    (method.apply(target, value) as T).getOrThrow()
}

main(): Unit {
    let target = ReflectionTarget()
    let info = ClassTypeInfo.of(target)
    let primitive = roundTrip(target, info, PrimitivePair(1, 2.0))
    let reference = roundTrip(target, info, ReferencePair(Leaf(3), 4))
    println("primitive pair: ${primitive.first}, ${primitive.second}")
    println("reference pair: ${reference.leaf.value}, ${reference.value}")
    println("tagged choice: ${describeChoice(roundTrip(target, info, TaggedChoice.Second(42)))}")
    let probe = info.getInstanceFunction("probe", TypeInfo.of<Unit>(), TypeInfo.of<EmptyChoice>(),
        TypeInfo.of<EmptyValue>(), TypeInfo.of<NumberChoice>(), TypeInfo.of<Option<Leaf>>(), TypeInfo.of<(Int64, Leaf)>())
    let emptyResult = probe.apply(target, (), EmptyChoice.Second, EmptyValue(), NumberChoice.Integer(5),
        Some(Leaf(6)), (7, Leaf(8)))

    let empty = info.getInstanceVariable("empty")
    let sharedEmpty = info.getStaticVariable("sharedEmpty")
    empty.setValue(target, EmptyValue())
    sharedEmpty.setValue(EmptyValue())
    println("empty values: ${emptyResult is EmptyValue}, " +
        "${empty.getValue(target) is EmptyValue}, ${sharedEmpty.getValue() is EmptyValue}")

    let returned = (info.getInstanceFunction("fixedArrayResult", []).apply(target) as VArray<Int64, $2>).getOrThrow()
    let values = (info.getInstanceVariable("values").getValue(target) as VArray<Int64, $2>).getOrThrow()
    let shared = (info.getStaticVariable("shared").getValue() as VArray<Int64, $2>).getOrThrow()
    for (i in 0..2) {
        println("fixed arrays: ${returned[i]}, ${values[i]}, ${shared[i]}")
    }

    let pair = info.getInstanceVariable("pair")
    let choice = info.getStaticVariable("choice")
    choice.setValue(TaggedChoice.Second(17))
    let (number, leaf) = (pair.getValue(target) as (Int64, Leaf)).getOrThrow()
    println("tuple field: ${number}, ${leaf.value}")
    let reflectedChoice = (choice.getValue() as TaggedChoice).getOrThrow()
    println("enum field: ${describeChoice(reflectedChoice)}, ${describeChoice(ReflectionTarget.choice)}")
}

func describeChoice(choice: TaggedChoice): String {
    match (choice) {
        case First => "First"
        case Second(value) => "Second(${value})"
    }
}
