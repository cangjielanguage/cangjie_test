// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f

let early = read(Good())
let late = source()

func source(): String {
    "late"
}

abstract class Source<T> {
    public func get(): T
}

class Good <: Source<Int64> {
    public func get(): Int64 {
        1
    }
}

abstract class Middle<T> <: Source<T> {}

class Other <: Middle<String> {
    public func get(): String {
        late
    }
}

func read(x: Source<Int64>): Int64 {
    (x).get()
}

main() {
    println(early)
}

/* SCAN
1
*/
