// EXEC: %compiler %enableEH %enableO2 %cmp_opt %f -o %output
// EXEC: %run %set_stdx_path %run_opt %output 2>&1 | compare %f
// EXEC: %compiler %enableEH -Os %cmp_opt %f -o %output.Os
// EXEC: %run %set_stdx_path %run_opt %output.Os 2>&1 | compare %f
// EXEC: %compiler %enableEH -Oz %cmp_opt %f -o %output.Oz
// EXEC: %run %set_stdx_path %run_opt %output.Oz 2>&1 | compare %f

// Generic perform/resume (including resume throwing and generic handler
// matching) must be partially instantiated under -O2/-Os/-Oz as well.

import stdx.effect.Command

class Eff<T> <: Command<T> {}

class EffInt <: Command<Int64> {}

class MyException <: Exception {
    init(message: String) {
        super(message)
    }
}

func performInGeneric<T>(): T {
    perform Eff<T>()
}

func runWith<T>(f: () -> T): T {
    try {
        f()
    } handle (_: EffInt) {
        resume with 77
    }
}

func runThrowing<T>(f: () -> T): T {
    try {
        f()
    } handle (_: EffInt) {
        resume throwing MyException("boom")
    }
}

func runHandlingGeneric<T>(v: T, f: () -> T): T {
    try {
        f()
    } handle (_: Eff<T>) {
        resume with v
    }
}

main() {
    try {
        println("perform=${performInGeneric<Int64>()}")
    } handle (_: Eff<Int64>) {
        resume with 42
    }
    println("resume=${runWith<Int64> { perform EffInt() }}")
    let s = runWith<String> { "val=${perform EffInt()}" }
    println("len=${s.size} str='${s}'")
    try {
        let v = runThrowing<Int64> { perform EffInt() }
        println("throwing v=${v}")
    } catch (e: MyException) {
        println("caught=${e.message}")
    }
    println("generic-handler=${runHandlingGeneric<Int64>(99) { perform Eff<Int64>() }}")
    0
}

// ASSERT: scan perform=42
// ASSERT: scan resume=77
// ASSERT: scan len=6 str='val=77'
// ASSERT: scan caught=boom
// ASSERT: scan generic-handler=99
// ASSERT: scan-not throwing v=
// ASSERT: regex-not core dumped
// ASSERT: regex-not stack trace

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
