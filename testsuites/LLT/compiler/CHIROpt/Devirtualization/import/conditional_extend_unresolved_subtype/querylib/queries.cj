// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package querylib

private interface I {
    func accepts(x: Any): Bool { x is Int64 }
}
private interface Marker {}
private interface Extra {}

private class Receiver<T> <: I {
    public func accepts(x: Any): Bool { x is String }
}
extend<T> Receiver<T> <: Extra where T <: Marker {}

private func probe(receiver: I, value: Any): Bool {
    receiver.accepts(value)
}

public func run<T>(value: Any): Bool {
    probe(Receiver<T>(), value)
}
