// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package p
public interface I { func f(): Int64 { 42 } }
public class C {}
extend C <: I {}

public interface J { func g(): Int64 { 7 } }
public class D {}
extend D <: J {}
