// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package mylib
public interface Foo {}
public interface Bar {}
public class Both <: Foo & Bar {}
public interface R { func f(): Int64 }
public interface I <: R { func f(): Int64 { 1 } }
public interface J <: R { func f(): Int64 { 2 } }
public class A<T> { public init() {} }
extend<T> A<T> <: I where T <: Foo {}
extend<T> A<T> <: J where T <: Bar {}
