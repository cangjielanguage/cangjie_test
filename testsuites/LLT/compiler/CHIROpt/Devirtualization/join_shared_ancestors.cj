// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt %enableDevirtualization -O2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

// Repeated diamonds share the same ancestors at each level.
interface Path1A {}
interface Path1B {}
interface Path2A <: Path1A & Path1B {}
interface Path2B <: Path1A & Path1B {}
interface Path3A <: Path2A & Path2B {}
interface Path3B <: Path2A & Path2B {}
interface Path4A <: Path3A & Path3B {}
interface Path4B <: Path3A & Path3B {}
interface Path5A <: Path4A & Path4B {}
interface Path5B <: Path4A & Path4B {}
interface Path6A <: Path5A & Path5B {}
interface Path6B <: Path5A & Path5B {}
interface Path7A <: Path6A & Path6B {}
interface Path7B <: Path6A & Path6B {}
interface Path8A <: Path7A & Path7B {}
interface Path8B <: Path7A & Path7B {}
interface Path9A <: Path8A & Path8B {}
interface Path9B <: Path8A & Path8B {}
interface Path10A <: Path9A & Path9B {}
interface Path10B <: Path9A & Path9B {}
interface Path11A <: Path10A & Path10B {}
interface Path11B <: Path10A & Path10B {}
interface Path12A <: Path11A & Path11B {}
interface Path12B <: Path11A & Path11B {}
interface Path13A <: Path12A & Path12B {}
interface Path13B <: Path12A & Path12B {}
interface Path14A <: Path13A & Path13B {}
interface Path14B <: Path13A & Path13B {}
interface Path15A <: Path14A & Path14B {}
interface Path15B <: Path14A & Path14B {}
interface Path16A <: Path15A & Path15B {}
interface Path16B <: Path15A & Path15B {}
interface Path17A <: Path16A & Path16B {}
interface Path17B <: Path16A & Path16B {}
interface Path18A <: Path17A & Path17B {}
interface Path18B <: Path17A & Path17B {}
interface Path19A <: Path18A & Path18B {}
interface Path19B <: Path18A & Path18B {}
interface Path20A <: Path19A & Path19B {}
interface Path20B <: Path19A & Path19B {}
interface Path21A <: Path20A & Path20B {}
interface Path21B <: Path20A & Path20B {}
interface Path22A <: Path21A & Path21B {}
interface Path22B <: Path21A & Path21B {}
interface Path23A <: Path22A & Path22B {}
interface Path23B <: Path22A & Path22B {}
interface Path24A <: Path23A & Path23B {}
interface Path24B <: Path23A & Path23B {}
interface Path25A <: Path24A & Path24B {}
interface Path25B <: Path24A & Path24B {}
interface Path26A <: Path25A & Path25B {}
interface Path26B <: Path25A & Path25B {}
interface Path27A <: Path26A & Path26B {}
interface Path27B <: Path26A & Path26B {}
interface Path28A <: Path27A & Path27B {}
interface Path28B <: Path27A & Path27B {}
interface Path29A <: Path28A & Path28B {}
interface Path29B <: Path28A & Path28B {}
interface Path30A <: Path29A & Path29B {}
interface Path30B <: Path29A & Path29B {}

interface Common <: Path30A & Path30B {}
interface Value <: Common {
    func read(): Int64
}
interface Left <: Value {}
interface Right <: Value {}
interface First <: Left & Right {}
interface Second <: Left & Right {}

class A <: First & Second {
    public func read(): Int64 { 11 }
}

class B <: First & Second {
    public func read(): Int64 { 22 }
}

// Joining the two concrete types must preserve dispatch through the shared interface.
public func readValue(useA: Bool): Int64 {
    var value: Value = A()
    if (useA) {
        value = A()
    } else {
        value = B()
    }
    return value.read()
}

main(): Int64 {
    if (readValue(true) != 11) { return 1 }
    if (readValue(false) != 22) { return 2 }
    return 0
}
