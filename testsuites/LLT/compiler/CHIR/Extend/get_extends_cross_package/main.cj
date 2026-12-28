// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: querylib
// EXEC: %compiler %cmp_opt %compile_lib_opt querylib/queries.cj -o libquerylib.%lib_extension
// EXEC: %compiler %cmp_opt %f -L . -lquerylib -o %n.o0
// RUN-EXEC: %run %run_opt %n.o0
// EXEC: %compiler %cmp_opt %f %enableO2 -L . -lquerylib -o %n.o2
// RUN-EXEC: %run %run_opt %n.o2

import querylib.*

interface Marker {}
class Good <: Marker {}
class Bad {}
class LibraryGood <: LibraryMarker {}
class Holder<T> {}
class Shape<T> {}

extend<T> Holder<T> <: Value where T <: Marker {
    public func read(): Int64 { 17 }
}

extend Shape<Int64> <: Value {
    public func read(): Int64 { 64 }
}

extend Shape<Bool> <: BoolValue {
    public func readBool(): Int64 { 8 }
}

func typed<T>(value: Holder<T>): Int64 where T <: Marker {
    let interfaceValue: Value = value
    interfaceValue.read()
}

func importedTyped<T>(value: LibraryHolder<T>): Int64 where T <: LibraryMarker {
    let interfaceValue: Value = value
    interfaceValue.read()
}

main(): Int64 {
    if (query(Holder<Good>()) != 17) { return 1 }
    if (query(Holder<Bad>()) != -1) { return 2 }
    if (query(Shape<Int64>()) != 64) { return 3 }
    if (queryBool(Shape<Bool>()) != 8) { return 4 }
    if (query(Shape<String>()) != -1) { return 5 }
    if (typed(Holder<Good>()) != 17) { return 6 }
    if (query(Shape<Bool>()) != -1) { return 7 }
    if (queryBool(Shape<Int64>()) != -1) { return 8 }
    if (query(LibraryHolder<LibraryGood>()) != 29) { return 9 }
    if (query(LibraryHolder<Bad>()) != -1) { return 10 }
    if (importedTyped(LibraryHolder<LibraryGood>()) != 29) { return 11 }
    return 0
}
