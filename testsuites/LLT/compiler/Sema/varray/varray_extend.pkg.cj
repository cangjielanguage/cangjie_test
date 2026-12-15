// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package varray_extension

extend VArray<Int64, $3> {
    public func foo(): Int64 { 42 }
}
extend VArray<Int64, $2> {
    public func foo(): Int64 { 24 }
}

extend VArray<UInt64, $2> {
    public func unsignedOnly(): Int64 { 64 }
}
