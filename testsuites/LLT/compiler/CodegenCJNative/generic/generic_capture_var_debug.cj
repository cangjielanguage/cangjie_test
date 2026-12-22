// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -g %f -o %output
// EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan 3
// ASSERT: scan ok
// ASSERT: scan 7

func captureGeneric<T>(x: T): T {
    var acc = x
    func get(): T {
        return acc
    }
    return get()
}

class Holder<T> {
    var value: T
    init(value: T) {
        this.value = value
    }

    func read(): T {
        var acc = value
        func get(): T {
            return acc
        }
        return get()
    }
}

main(): Unit {
    println(captureGeneric<Int64>(3))
    println(captureGeneric<String>("ok"))
    println(Holder<Int64>(7).read())
}
