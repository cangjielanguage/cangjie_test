// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC-PIPE-0: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC-PIPE-0: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -O0 -g %f -o %output
// EXEC-PIPE-0: %run %run_opt %output %run_args

interface Reader {
    func read(): Int64
    func defaultRead(): Int64 { 1 }
}

open class Parent {
    public let base: Int64
    public init() { base = 1 }
    public func inheritedRead(): Int64 { base }
}

func globalRead(unused: Victim): Int64 { 1 }

class Victim <: Parent & Reader {
    public var p: Int64
    public func read(): Int64 { p }
    public static func staticRead(unused: Victim): Int64 { 1 }

    public init(value: Int64) {
        super()
        p = value
    }

    public init() { this(42) }

    public init(fail: Bool, other: Victim) {
        super()
        try {
            if (fail) { throw Exception() }
            p = 42
        } catch (_: Exception) {
            // Calls on another instance are valid while this.p is uninitialized.
            other.read()
            other.inheritedRead()
            let otherReader: Reader = other
            otherReader.read()
            var reassignedReader: Reader = other
            reassignedReader = other
            reassignedReader.read()
            try {
                other.read()
                otherReader.read()
                other.inheritedRead()
            } catch (_: Exception) {}
            p = 0
        }
        // All members are initialized on both paths before calling this's methods.
        let self: Reader = this
        Victim.staticRead(this)
        globalRead(this)
        let option: ?Reader = this
        if (match (option) { case Some(value) => value.read() != p; case None => true }) {
            throw Exception("wrong optional receiver")
        }
        var reassignedSelf: Reader = this
        reassignedSelf = this
        if (reassignedSelf.read() != p) { throw Exception("wrong reassigned receiver") }
        read()
        self.read()
        inheritedRead()
        defaultRead()
        try {
            read()
            self.read()
            inheritedRead()
            defaultRead()
        } catch (_: Exception) {}
    }
}

// Both the method reference and the call in the try block use this only for static dispatch.
open class StaticDispatch {
    let callback = value
    var x: Int64

    public static func value(): Int64 { 42 }

    public init() {
        try {
            x = value()
        } catch (_: Exception) {
            x = -1
        }
    }

    public func read(): Int64 { callback() + x }
}

main(): Int64 {
    if (StaticDispatch().read() != 84) { return 3 }
    let other = Victim()
    if (Victim(true, other).read() != 0) { return 1 }
    if (Victim(false, other).read() != 42) { return 2 }
    return 0
}
