// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: a.cj b.cj c.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt a.cj -o a.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt b.cj -o b.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt c.cj -o c.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt %f -o result.%middle
// EXEC: %move pb.cjo unused.cjo
// EXEC: %compiler %cmp_opt %compile_lib_opt %f -o result.%middle

package consumer

import pc.*
import pa.*

public func sum(): Int64 { fromC() + value() }
