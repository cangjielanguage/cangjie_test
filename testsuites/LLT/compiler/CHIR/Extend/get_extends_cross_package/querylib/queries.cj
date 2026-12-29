// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package querylib

public interface Value {
    func read(): Int64
}

public interface BoolValue {
    func readBool(): Int64
}

public interface LibraryMarker {}

public class LibraryHolder<T> {
    public init() {}
}

// Importing this extension must retain its condition and generic substitution.
extend<T> LibraryHolder<T> <: Value where T <: LibraryMarker {
    public func read(): Int64 { 29 }
}

// This separately compiled function cannot specialize its interface lookup to
// the concrete receiver types used by the main package.
public func query(value: Any): Int64 {
    if (value is Value) {
        return (value as Value).getOrThrow().read()
    }
    return -1
}

public func queryBool(value: Any): Int64 {
    if (value is BoolValue) {
        return (value as BoolValue).getOrThrow().readBool()
    }
    return -1
}
