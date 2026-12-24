// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f

class Holder { var y = 7 }
open class Base { public var h = Holder() }

// Field initializers run before Base initializes h.
class Wrapped <: Base { var b = (this).h.y }
class Bare <: Base { var b = this.h.y }
class Implicit <: Base { var b = h.y }

// Each explicit super receiver should produce only the initializer diagnostic.
class Parent <: Base { var b = (super).h.y }
class Nested <: Base { var b = ((super)).h.y }

main() {}

// ASSERT: scan-2 error: 'super' is not allowed to initialize non-static member
// ASSERT: scan receiver_inherited_field.cj:18:33:
// ASSERT: scan receiver_inherited_field.cj:19:34:
// ASSERT: scan-3 error: super member 'h' is not allowed to be used before calling super()
// ASSERT: scan receiver_inherited_field.cj:13:33:
// ASSERT: scan receiver_inherited_field.cj:14:30:
// ASSERT: scan receiver_inherited_field.cj:15:34:
// ASSERT: scan 5 errors generated, 5 errors printed.
