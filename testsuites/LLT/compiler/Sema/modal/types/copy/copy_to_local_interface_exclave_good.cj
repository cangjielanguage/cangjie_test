// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %local %enableO2 %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output %run_args

interface I {
    func value(this @local?): Int64
}
struct S <: Copyable & I {
    let n: Int64
    init(n: Int64) { this.n = n }
    public func value(this @local?): Int64 { n }
}
exclave func full(x: S): I @local! { x }
exclave func half(x: S): I @local? { x }
exclave func optionalFull(x: S): ?I @local! { x }
exclave func optionalHalf(x: S): ?I @local? { x }
exclave func nestedFull(x: S): ??I @local! { x }
exclave func nestedHalf(x: S): ??I @local? { x }
func blockFull(x: S): I @local! { exclave { x } }
func blockHalf(x: S): I @local? { exclave { x } }
exclave func externalFull(x: S @local!): I @local! { x }
func optionalValue(): ?Int64 @local! { 1 }
func nestedValue(x: Int64 @local!): ??Int64 @local! { x }
func read(x: ?I @local?): Int64 {
    match (x) {
        case Some(v) => v.value()
        case None => -1
    }
}
func readNested(x: ??I @local?): Int64 {
    match (x) {
        case Some(v) => read(v)
        case None => -1
    }
}
func readNestedValue(x: ??Int64 @local?): Int64 {
    match (x) {
        case Some(Some(v)) => v
        case _ => -1
    }
}
main(): Int64 {
    let x = S(7)
    let localValue: S @local! = S(42)
    if (externalFull(localValue).value() != 42 || (optionalValue() ?? 0) != 1 ||
        readNestedValue(nestedValue(2)) != 2) { return 1 }
    if (full(x).value() != 7 || half(x).value() != 7 || blockFull(x).value() != 7 ||
        blockHalf(x).value() != 7 || read(optionalFull(x)) != 7 || read(optionalHalf(x)) != 7 ||
        readNested(nestedFull(x)) != 7 || readNested(nestedHalf(x)) != 7) { return 1 }
    0
}
