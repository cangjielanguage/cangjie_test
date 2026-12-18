// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt left/one.cj right/two.cj --output-type=dylib -o libdemo.%dylib_suffix

// SEPARATE-FILE: left/one.cj
package demo
public func fromLeft(): Int64 { 1 }

// SEPARATE-FILE: right/two.cj
package demo
public func fromRight(): Int64 { 2 }
