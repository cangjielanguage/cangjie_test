// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %output

import std.reflect.*
@Annotation[target: [GlobalFunction]]
public class Tag<T> {
    public let value: T
    public const init(value: T) { this.value = value }
}
@Tag[5]
public func first(): Int64 { 1 }
@Tag["text"]
public func second(): Int64 { 2 }

main(): Int64 {
    let pkg = PackageInfo.get("default")
    let firstTag = pkg.getFunction("first").findAnnotation<Tag<Int64>>()
    let secondTag = pkg.getFunction("second").findAnnotation<Tag<String>>()
    match (firstTag) { case Some(tag) => if (tag.value != 5) { return 1 }; case _ => return 1 }
    match (secondTag) { case Some(tag) => if (tag.value != "text") { return 1 }; case _ => return 1 }
    if (first() + second() != 3) { return 1 }
    return 0
}
