// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt %enableO2 %save_temps_opt=. %compile_lib_opt %f -o libparam.%lib_extension
// EXEC: %llvmDissembler %n.opt.bc -o %n.opt.ll
// EXEC-PIPE: %cat %n.opt.ll | compare %f
// ASSERT: regex-3 call .*@CJ_LLVM_BlackHole\(

import std.runtime.blackBox

public func keepParam(x: Int64): Int64 {
    return blackBox(x)
}

public func keepLiteral(): Int64 {
    return blackBox(42)
}

public struct Point {
    public let x: Int64
    public init(x: Int64) { this.x = x }
}

public func keepStruct(p: Point): Point {
    return blackBox(p)
}
