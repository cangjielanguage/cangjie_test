// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

class Box {
    let value: Int64
    exclave init(this @local!, value: Int64) { this.value = value }
    func read(this @local?): Int64 { value }
}

func captureInside(): (() -> Int64) @local? {
    return exclave {
        let box: Box @local? = Box(7) @local!
        @local? func helper(): Int64 { box.read() }
        { => helper() }
    }
}

func nestedFunctionLocal(): (() -> Int64) @local? {
    return exclave {
        { =>
            let box: Box @local? = Box(9) @local!
            @local? func helper(): Int64 { box.read() }
            helper()
        }
    }
}

main(): Int64 {
    let a = captureInside()
    if (a() != 7) {
        return 1
    }
    let b = nestedFunctionLocal()
    if (b() != 9) {
        return 1
    }
    return 0
}
