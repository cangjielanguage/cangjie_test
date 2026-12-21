// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %n.%suffix
// EXEC: %run %run_opt %n.%suffix

func mayThrow(): Int64 {
    throw Exception("boom")
}

class AssignedInTryAndCatch {
    static var a: Int64
    static var b: Int64
    static init() {
        try {
            a = 1
            b = 2
        } catch (e: Exception) {
            a = 3
        } finally {
            b = 4
        }
    }
}

class AssignedInCatchOnly {
    static var a: Int64
    static init() {
        try {
            a = 4
            mayThrow()
        } catch (e: Exception) {
            a = 5
        }
    }
}

class AssignedInTryAndCatchNeverCompletes {
    var a: Int64
    init(flag: Bool) {
        try {
            a = 6
        } catch (e: Exception) {
            if (flag) {
                throw e
            } else {
                throw Exception("rethrow")
            }
        }
    }
}

func fail(): Nothing { throw Exception("fail") }
func flag(): Bool { false }
func makeValue(): Int64 { 1 }

class RethrowingCatch {
    static let x: Int64
    static init() {
        try {
            if (flag()) {
                x = 1
                throw Exception("fail")
            }
        } catch (e: Exception) {
            throw e
        }
        x = 2
    }
}

class NestedRethrowingCatch {
    static let x: Int64
    static init() {
        try {
            try {
                if (flag()) {
                    x = 1
                    throw Exception("fail")
                }
            } catch (e: Exception) {
                throw e
            }
        } catch (e: Exception) {
            throw e
        }
        x = 2
    }
}

class NestedRethrowWithFinally {
    static let x: Int64
    static var count = 0
    static init() {
        try {
            try {
                try {
                    if (flag()) {
                        x = 1
                        fail()
                    }
                } finally {
                    count++
                }
            } catch (e: Exception) {
                throw e
            }
        } finally {
            count++
        }
        x = 3
    }
}

class NothingCatch {
    static var x: Int64
    static init() {
        try {
            x = makeValue()
        } catch (e: Exception) {
            fail()
        }
    }
}

main(): Int64 {
    var x: Int64
    var y: Int64
    try {
        x = mayThrow()
        y = 1
    } catch (e: Exception) {
        x = 2
    } finally {
        y = 3
    }
    var a: Int64 = 0
    try {
        a = AssignedInTryAndCatchNeverCompletes(true).a
    } catch (e: Exception) {
    }
    println(a)
    println(AssignedInTryAndCatch.a)
    println(AssignedInTryAndCatch.b)
    println(AssignedInCatchOnly.a)
    println(x)
    println(y)
    println(RethrowingCatch.x)
    println(NothingCatch.x)
    println(NestedRethrowingCatch.x)
    println(NestedRethrowWithFinally.x)
    println(NestedRethrowWithFinally.count)
    0
}

// ASSERT: scan 6 1 4 5 2 3 2 1 2 3 2
