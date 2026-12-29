// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %mkdir tmps
// EXEC: %compiler %cmp_opt %compile_lib_opt %disableAPC %f %save_temps_opt=tmps
// EXEC: %llvmDissembler tmps/%n.bc -o tmps/%n.ll
// EXEC-PIPE: %cat tmps/%n.ll 2>&1 | compare %f
// ASSERT: regex @_CN7default5gByteE = global i8 1, align 1\b
// ASSERT: regex @_CN7default5gBoolE = global i1 true, align 1\b
// ASSERT: regex @_CN7default6gShortE = global i16 2, align 2\b
// ASSERT: regex @_CN7default4gIntE = global i32 3, align 4\b
// ASSERT: regex @_CN7default5gLongE = global i64 4, align 8\b
// ASSERT: regex @_CN7default6gFloatE = global float .*, align 4\b
// ASSERT: regex @_CN7default7gDoubleE = global double .*, align 8\b
// ASSERT: regex @_CN7default3gC8E = global %"record\.default:C8" zeroinitializer, align 8\b

public var gByte: Int8 = 1
public var gBool: Bool = true
public var gShort: Int16 = 2
public var gInt: Int32 = 3
public var gLong: Int64 = 4
public var gFloat: Float32 = 5.0
public var gDouble: Float64 = 6.0

@C
public struct C8 {
    var a: Int64 = 0
    var b: Int8 = 0
}

public var gC8 = C8()
