// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f

open class Animal {
    public var n: Int64
    init(n: Int64) { this.n = n }
    exclave init(this @local!, n: Int64) { this.n = n }
}

class Dog <: Animal {
    init(n: Int64) { super(n) }
    exclave init(this @local!, n: Int64) { super(n) }
}

struct Point <: Copyable {
    public var x: Int64
    init(x: Int64) { this.x = x }
}

func mkDog(n: Int64): Dog { Dog(n) }
func takeAnimal(a: Animal): Int64 { a.n }
func takeOptDog(a: Option<Dog>): Int64 {
    match (a) {
        case Some(v) => v.n
        case None => 0
    }
}

func mkPoint(n: Int64): Point { Point(n) }
func takeLocalPoint(p: Point @ local!): Int64 { p.x }

// f returns a local Dog; g takes a maybe-local Animal.
exclave func mkDogLocal(n: Int64): Dog @ local! { Dog(n) }
func takeAnimalMaybe(a: Animal @ local?): Int64 { a.n }
func takeOptDogMaybe(a: Option<Dog> @ local?): Int64 {
    match (a) {
        case Some(v) => v.n
        case None => 0
    }
}
exclave func takeOptDogLocal(a: Option<Dog> @ local!): Int64 {
    match (a) {
        case Some(v) => v.n
        case None => 0
    }
}

func identity<T>(x: T): T { x }

main() {
    // (A)->B composed with (C)->D where B <: C directly.
    let direct = mkDog ~> takeAnimal
    let directTyped: ((Int64) -> Int64) = direct
    println("${directTyped(1)}")

    // B is implicitly wrapped by Some: B <: Option<B>.
    let boxed = mkDog ~> takeOptDog
    println("${boxed(2)}")

    // B is Copyable, so B <: B @local! after mode conversion.
    let copyLocal = mkPoint ~> takeLocalPoint
    println("${copyLocal(3)}")

    // Modal operands: B @local! <: C @local? (direct subtype plus mode).
    let modalDirect = mkDogLocal ~> takeAnimalMaybe
    println("${modalDirect(4)}")

    // Modal operands: B @local! <: Option<B> @local? (Some boxing plus mode).
    let modalBoxed = mkDogLocal ~> takeOptDogMaybe
    println("${modalBoxed(5)}")

    // Modal operands: B @local! <: Option<B> @local! (Some boxing keeps the mode).
    let modalBoxedLocal = mkDogLocal ~> takeOptDogLocal
    println("${modalBoxedLocal(6)}")

    // Generic function operand with explicit type arguments.
    let viaGeneric = identity<Animal> ~> takeAnimal
    let viaGenericTyped: ((Animal) -> Int64) = viaGeneric
    println("${viaGenericTyped(Dog(7))}")

    // Chaining through a generic function keeps the middle type.
    let chain = mkDog ~> identity<Dog> ~> takeAnimal
    println("${chain(8)}")
}

/* SCAN
1
2
3
4
5
6
7
8
*/
