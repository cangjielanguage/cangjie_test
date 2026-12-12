// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: generic_lib.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt generic_lib.cj -o libgeneric_lib.%middle
// ERRCHECK: %compiler %cmp_opt %compile_lib_opt --import-path . %f -o %output

import generic_lib

class Child <: generic_lib.C<generic_lib.I> {}

class Valid <: generic_lib.C<generic_lib.Impl> {}

// ASSERT: scan-1 can not instantiate 'Generics-T' by interface or abstract class 'Interface-I' for it has unimplemented static member
// ASSERT: scan-1 qualified_inherit.cj:13:30:
// ASSERT: scan 1 error generated
