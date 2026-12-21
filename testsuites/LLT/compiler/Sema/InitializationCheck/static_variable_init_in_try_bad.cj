// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %f -o %output %diag_json 2>&1 | compare %f

func mayThrow(): Int64 {
    throw Exception("boom")
}

class OnlyAssignedInTry {
    static var s: Int64
    static init() {
        try {
            s = mayThrow()
        } catch (e: Exception) {
        }
    }
}

class UsedAfterTryInStaticInit {
    static var sv: Int64
    static init() {
        try {
            mayThrow()
            sv = 1
        } catch (e: Exception) {
        }
        println(sv)
    }
}

class Box {
    var v: Int64 = 42
}

class PropertySource {
    static prop p: Box {
        get() {
            throw Exception("getter failed")
        }
    }
}

class OnlyAssignedFromPropertyInTry {
    static var s: Box
    static init() {
        try {
            s = PropertySource.p
        } catch (e: Exception) {
        }
    }
}

var unarySource: Int64 = Int64.Min

class OnlyAssignedFromUnaryInTry {
    static var s: Int64
    static init() {
        try {
            s = -unarySource
        } catch (e: Exception) {
            println("caught ${e}")
        }
    }
}

class Res <: Resource {
    public func isClosed(): Bool { false }
    public func close(): Unit {}
}

func acquire(): Res { throw Exception("fail") }

class ResourceAcquisitionMayFail {
    static var s: Int64
    static init() {
        try (r = acquire()) {
            s = 42
        } catch (e: Exception) {
            println("caught")
        }
    }
}

main(): Int64 {
    var x: Int64
    try {
        x = mayThrow()
    } catch (e: Exception) {
    }
    println(x)
    println(OnlyAssignedFromPropertyInTry.s.v)
    println(OnlyAssignedFromUnaryInTry.s)
    0
}

// ASSERT: scan-5 "DiagKind": "sema_type_uninitialized_static_field",
// ASSERT: scan-4 "Message": "the static member variable 's' is not initialized",
// ASSERT: scan-1 "Message": "the static member variable 'sv' is not initialized",
// ASSERT: scan-1 "DiagKind": "sema_used_before_initialization",
// ASSERT: scan "Errors": 6,
