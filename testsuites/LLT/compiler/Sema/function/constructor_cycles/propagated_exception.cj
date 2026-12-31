// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan stop,forwarded,branched

// check can exit before the recursive call even though its return type is Unit.
class Countdown {
    init(n: Int64) { step(n) }
}

func check(n: Int64): Unit {
    if (n == 0) {
        throw Exception("stop")
    }
}

func step(n: Int64): Unit {
    check(n)
    Countdown(n - 1)
}

func fail(): Unit { throw Exception("forwarded") }
func report(): Unit { fail() }

class Forwarded {
    init() {
        try {
            report()
            makeForwarded()
        } catch (e: Exception) {
            print(e.message)
        }
    }
}

func makeForwarded(): Forwarded { Forwarded() }

func validate(flag: Bool): Unit {
    if (flag) {
        throw Exception("branched")
    } else {
        throw Exception("other")
    }
}

class Branched {
    init(flag: Bool) {
        try {
            validate(flag)
            makeBranched()
        } catch (e: Exception) {
            println(e.message)
        }
    }
}

func makeBranched(): Branched { Branched(false) }

main(): Unit {
    try {
        Countdown(3)
        ()
    } catch (e: Exception) {
        print(e.message)
    }
    print(",")
    Forwarded()
    print(",")
    Branched(true)
    ()
}
