// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE-1: %compiler %local %cmp_opt -Woff unused -o %n.%suffix %f 2>&1 | compare %f
// ASSERT: scan error: function 'close' is deprecated. base cleanup.
// ASSERT: scan-not alternate cleanup.
// ASSERT: scan try_with_resource_receiver.cj:32:10:
// ASSERT: scan try_with_resource_receiver.cj:36:10:
// ASSERT: scan 2 errors generated, 2 errors printed.

open class Base <: Resource {
    public func isClosed(): Bool { false }
    @Deprecated["base cleanup.", strict: true]
    public func close(): Unit {}
}

interface LegacyMut {
    @Deprecated["alternate cleanup.", strict: true]
    mut func close(): Unit
}

interface LocalCleanup {
    @Deprecated["alternate cleanup.", strict: true]
    func close(this @local?): Unit
}

func useMut<T>(x: T): Unit where T <: Base & LegacyMut {
    try (r = x) {}
}

func useLocal<T>(x: T): Unit where T <: LocalCleanup & Base {
    try (r = x) {}
}

open class Current <: Resource {
    public func isClosed(): Bool { false }
    public func close(): Unit {}
}

// Only the overload on the other bound is deprecated.
func useCurrent<T>(x: T): Unit where T <: Current & LocalCleanup {
    try (r = x) {}
}

main() {}
