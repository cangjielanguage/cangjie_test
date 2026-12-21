/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// EXEC-PIPE: %compiler %cmp_opt %f --dump-ir --dump-to-screen -o %output 2>&1 | compare %f
// ASSERT: scan @"default:GenericChild<T>_ed_default:GenericMaker<T>.ft" = private global [2 x i8*] zeroinitializer
// ASSERT: scan @"default:DefaultChild<T>_ed_default:DefaultMaker<T>.ft" = private global [2 x i8*] [i8* bitcast

public interface GenericMaker<T> {
    static func make(): Int64
}

public interface GenericChild<T> <: GenericMaker<T> {}

public interface DefaultMaker<T> {
    static func make(): Int64 {
        7
    }
}

public interface DefaultChild<T> <: DefaultMaker<T> {}

main(): Int64 {
    return 0
}
