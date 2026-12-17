// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
5,9,9,13,13
*/
// EXEC: %compiler -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
5,9,9,13,13
*/
// EXEC: %compiler -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
5,9,9,13,13
*/

interface Reader<T> {
    func getValue(): T
    func read(): T { return getValue() }
}

struct Value<T> <: Reader<T> {
    var value: T
    init(value: T) { this.value = value }
    public func getValue(): T { return value }
    func ownRead(): T { return value }

    mut func bindDefault(replacement: T): () -> T {
        let bound = read
        value = replacement
        return bound
    }

    mut func bindOwn(replacement: T): () -> T {
        let bound = ownRead
        value = replacement
        return bound
    }

    func bindFromValue(): () -> T {
        let bound = read
        return bound
    }
}

main() {
    var value = Value<Int64>(5)
    // A non-mut method value binds the struct value at the reference point.
    // Changing the original struct and returning the closure must be safe.
    let first = value.bindDefault(9)
    let afterDefault = value.getValue()
    let second = value.bindOwn(13)
    let afterOwn = value.getValue()
    let third = value.bindFromValue()
    println("${first()},${afterDefault},${second()},${afterOwn},${third()}")
}
