// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %diag_json --error-count-limit=all %f -o %output

func afterBreak() {
    var x: Int64
    var y: Int64
    while (true) {
        break
        x = 1
        println(x)
        println(y)
    }
}

func afterContinue() {
    var x: Int64
    var y: Int64
    while (true) {
        continue
        x = 1
        println(x)
        println(y)
    }
}

func afterReturn() {
    var x: Int64
    var y: Int64
    return ()
    x = 1
    println(x)
    println(y)
}

func afterThrow() {
    var x: Int64
    var y: Int64
    throw Exception()
    x = 1
    println(x)
    println(y)
}

func afterThrowInTry() {
    var x: Int64
    var y: Int64
    try {
        throw Exception()
        x = 1
        println(x)
        println(y)
    } catch (_: Exception) {
        println(x)
    }
}

func afterThrowInCatch() {
    var x: Int64
    var y: Int64
    try {
        throw Exception()
    } catch (e: Exception) {
        throw e
        x = 1
        println(x)
        println(y)
    }
}

main() {}

// ASSERT: scan-7 "DiagKind": "sema_used_before_initialization"
// ASSERT: scan "Errors": 7,
