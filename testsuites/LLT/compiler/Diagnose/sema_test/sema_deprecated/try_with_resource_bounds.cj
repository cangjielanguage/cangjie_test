// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused -o %n.%suffix %f 2>&1 | compare %f
// ASSERT: scan error: function 'close' is deprecated. old cleanup.
// ASSERT: scan try_with_resource_bounds.cj:20:10:
// ASSERT: scan try_with_resource_bounds.cj:24:10:
// ASSERT: scan 2 errors generated, 2 errors printed.

interface Legacy {
    @Deprecated["old cleanup.", strict: true]
    func close(): Unit
}

func resourceFirst<T>(x: T): Unit where T <: Resource & Legacy {
    try (r = x) {}
}

func legacyFirst<T>(x: T): Unit where T <: Legacy & Resource {
    try (r = x) {}
}

// The inherited concrete implementation takes precedence over Legacy.close.
open class Base <: Resource {
    public func isClosed(): Bool { false }
    public func close(): Unit {}
}

func concreteBound<T>(x: T): Unit where T <: Base & Legacy {
    try (r = x) {}
}

main() {}
