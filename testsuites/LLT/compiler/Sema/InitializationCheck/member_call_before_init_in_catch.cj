// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for #2310: catch paths must reject member calls and standalone this before initialization.
// EXEC-PIPE-1: %compiler -O0 %f -o %output %diag_json --error-count-limit=all 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O2 %f -o %output %diag_json --error-count-limit=all 2>&1 | compare %f
// EXEC-PIPE-1: %compiler -O0 -g %f -o %output %diag_json --error-count-limit=all 2>&1 | compare %f

class Payload {
    public let value: Int64
    public init(value: Int64) { this.value = value }
}

interface Reader {
    func read(): Int64
}

class InterfaceCall <: Reader {
    var p: Payload
    public func read(): Int64 { p.value }
    init(fail: Bool) {
        try {
            if (fail) { throw Exception() }
            p = Payload(42)
        } catch (_: Exception) {
            let self: Reader = this
            self.read()
            p = Payload(0)
        }
    }
}

class InterfaceTryCall <: Reader {
    var p: Payload
    public func read(): Int64 { p.value }
    init(fail: Bool) {
        try {
            if (fail) { throw Exception() }
            p = Payload(42)
        } catch (_: Exception) {
            let self: Reader = this
            try { self.read() } catch (_: Exception) {}
            p = Payload(0)
        }
    }
}

open class OpenParent {
    public open func read(): Int64 { 1 }
}

class OpenCall <: OpenParent {
    var p: Payload
    init(fail: Bool) {
        try {
            if (fail) { throw Exception() }
            p = Payload(42)
        } catch (_: Exception) {
            let self: OpenParent = this
            self.read()
            p = Payload(0)
        }
    }
}

class OpenTryCall <: OpenParent {
    var p: Payload
    init(fail: Bool) {
        try {
            if (fail) { throw Exception() }
            p = Payload(42)
        } catch (_: Exception) {
            let self: OpenParent = this
            try { self.read() } catch (_: Exception) {}
            p = Payload(0)
        }
    }
}

open class Parent {
    public func inheritedRead(): Int64 { 1 }
}

class InheritedCall <: Parent {
    var p: Payload
    init(fail: Bool) {
        try {
            if (fail) { throw Exception() }
            p = Payload(42)
        } catch (_: Exception) {
            inheritedRead()
            p = Payload(0)
        }
    }
}

class InheritedTryCall <: Parent {
    var p: Payload
    init(fail: Bool) {
        try {
            if (fail) { throw Exception() }
            p = Payload(42)
        } catch (_: Exception) {
            try { inheritedRead() } catch (_: Exception) {}
            p = Payload(0)
        }
    }
}

interface DefaultReader {
    func defaultRead(): Int64 { 1 }
}

class DefaultCall <: DefaultReader {
    var p: Payload
    init(fail: Bool) {
        try {
            if (fail) { throw Exception() }
            p = Payload(42)
        } catch (_: Exception) {
            defaultRead()
            p = Payload(0)
        }
    }
}

struct StructCall {
    var p: Int64
    func read(): Int64 { p }
    init(fail: Bool) {
        try {
            if (fail) { throw Exception() }
            p = 42
        } catch (_: Exception) {
            read()
            p = 0
        }
    }
}

class DirectCall {
    var p: Payload
    func read(): Int64 { p.value }
    init(fail: Bool) {
        try {
            if (fail) { throw Exception() }
            p = Payload(42)
        } catch (_: Exception) {
            read()
            p = Payload(0)
        }
    }
}

class GlobalEscape {
    var p: Payload
    public func read(): Int64 { p.value }
    init(fail: Bool) {
        try {
            if (fail) { throw Exception() }
            p = Payload(42)
        } catch (_: Exception) {
            consume(this)
            p = Payload(0)
        }
    }
}
func consume(value: GlobalEscape): Int64 { value.read() }

class OptionalEscape <: Reader {
    var p: Payload
    public func read(): Int64 { p.value }
    init(fail: Bool) {
        try {
            if (fail) { throw Exception() }
            p = Payload(42)
        } catch (_: Exception) {
            let self: ?Reader = this
            match (self) { case Some(value) => value.read(); case None => 0 }
            p = Payload(0)
        }
    }
}

class RepeatedAlias <: Reader {
    var p: Payload
    public func read(): Int64 { p.value }
    init(fail: Bool) {
        try {
            if (fail) { throw Exception() }
            p = Payload(42)
        } catch (_: Exception) {
            var self: Reader = this
            if (fail) { self = this }
            self.read()
            p = Payload(0)
        }
    }
}

class SuperCall <: Parent {
    var p: Payload
    init(fail: Bool) {
        try {
            if (fail) { throw Exception() }
            p = Payload(42)
        } catch (_: Exception) {
            super.inheritedRead()
            p = Payload(0)
        }
    }
}

main() {}

// ASSERT: scan-14 "DiagKind": "chir_illegal_usage_of_member"
// ASSERT: scan-not "Line": 0,
// ASSERT: scan "Errors": 14
