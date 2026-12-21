// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused -o %n.%suffix %f 2>&1 | compare %f
// ASSERT: scan error: function 'isClosed' is deprecated. old status.
// ASSERT: scan error: function 'close' is deprecated. old cleanup.
// ASSERT: scan try_with_resource_error.cj:29:10:
// ASSERT: scan 2 errors generated, 2 errors printed.

class Res <: Resource {
    @Deprecated["old status.", strict: true]
    public func isClosed(): Bool { false }

    @Deprecated["old cleanup.", strict: true]
    public func close(): Unit {}
}

@Deprecated[strict: true]
func legacy() {
    try (r = Res()) {}
}

main() {
    try (r: Resource = Res()) {}
    try (r = Res()) {}
}
