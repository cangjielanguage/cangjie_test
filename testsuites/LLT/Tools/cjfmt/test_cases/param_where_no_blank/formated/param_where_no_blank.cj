// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

interface VeryLongInterfaceNameOne {}

interface VeryLongInterfaceNameTwo {}

interface VeryLongInterfaceNameThree {}

interface VeryLongInterfaceNameFour {}

func genericFunc<T, U>(a: T,
    b: U): Unit where T <: VeryLongInterfaceNameOne & VeryLongInterfaceNameTwo & VeryLongInterfaceNameThree,
    U <: VeryLongInterfaceNameFour {}

main() {}
