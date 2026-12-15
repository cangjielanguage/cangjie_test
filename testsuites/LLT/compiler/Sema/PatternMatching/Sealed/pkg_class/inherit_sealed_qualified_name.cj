// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ./pkga.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt pkga.cj -o pkga.%middle
// ERRCHECK: %compiler %cmp_opt %diag_json pkga.%middle %f -o %output

import pkga

class C <: pkga.A {}

main() {}

// ASSERT: scan-1 sema_cannot_inherit_sealed
// ASSERT: scan "Errors": 1
