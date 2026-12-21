// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// ERRCHECK: %compiler %cmp_opt left/a.cj mid/a.cj right/a.cj --output-type=dylib -o libdemo.%dylib_suffix
// ASSERT: scan source files 'left/a.cj' and 'mid/a.cj' have the same file name in different directories. Rename one of the files.

// SEPARATE-FILE: left/a.cj
package demo
public func fromLeft(): Int64 { 1 }

// SEPARATE-FILE: mid/a.cj
package demo
public func fromMid(): Int64 { 2 }

// SEPARATE-FILE: right/a.cj
package demo
public func fromRight(): Int64 { 3 }
