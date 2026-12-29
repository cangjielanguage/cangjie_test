// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt %local -O0 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt %local -O2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

var finalized: Int64 = 0

class Resource {
    let value: Int64

    public exclave init(this @ local!, value: Int64) {
        this.value = value
    }

    public init(this @ local!, fail: Bool) {
        exclave {
            this(Int64(1))
            // An exit from a lambda or loop body does not complete the constructor.
            let task = { => 1 }
            for (i in 0..2) {
                let _ = task()
            }
            if (fail) { throw Exception("outer constructor") }
        }
    }

    ~init(this @ local!) {
        finalized += 1
    }
}

func construct(fail: Bool): Bool {
    try {
        let _ = Resource(fail)
    } catch (_: Exception) {
        return false
    }
    return true
}

main(): Int64 {
    if (!construct(false) || finalized != 1) { return 1 }
    if (construct(true) || finalized != 1) { return 2 }
    return 0
}
