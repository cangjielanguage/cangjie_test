// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE: %compiler %cmp_opt -Woff unused -o %n.%suffix %f 2>&1 | compare %f
// ASSERT: scan warning: function 'close' is deprecated. use shutdown instead.
// ASSERT: scan try_with_resource_warning.cj:30:10:
// ASSERT: scan try_with_resource_warning.cj:30:25:
// ASSERT: scan 2 warnings generated, 2 warnings printed.

class Res <: Resource {
    public func isClosed(): Bool { false }

    @Deprecated["use shutdown instead."]
    public func close(): Unit {}

    @Deprecated[strict: true]
    public func close(reason: String): Unit {}
}

@Deprecated
func legacy() {
    try (r = Res()) {}
}

main() {
    try (first = Res(), second = Res()) {}
}
