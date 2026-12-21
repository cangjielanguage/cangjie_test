// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %frontendCompiler %typecheck %cmp_opt %f

// The receiver of NS.create() is a type parameter, not an instance member of SocketCommon.
interface PlatformSocket<NS> {
    static func create(): NS
}

class Impl <: PlatformSocket<Impl> {
    public static func create(): Impl {
        Impl()
    }
}

class SocketCommon<NS> where NS <: PlatformSocket<NS> {
    public init(create: () -> NS, kind: Int64) {}

    public init(net: Int64) {
        this({ => NS.create()}, net)
    }
}

main() {
    let _ = SocketCommon<Impl>(1)
}
