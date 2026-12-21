// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %f -Woff all %diag_json --error-count-limit=all 2>&1

interface A { mut prop p: Int64 }
interface B { prop p: Int64 { get() { 1 } } }
interface D { prop p: Int64 }
interface E { mut prop p: Int64 { get() { 2 } set(_) {} } }
interface F<T> { prop p: T }

class C <: A & B {}
class Reverse <: D & E {}
interface Combined <: A & B {}
abstract class BothAbstract <: A & D {}
class BothDefault <: B & E {}
class Triple <: A & D & F<Int64> {}
class Instantiated <: A & F<Int64> {}

class ExplicitRead <: A & B {
    public override prop p: Int64 { get() { 1 } }
}

class ExplicitWrite <: A & B {
    public mut prop p: Int64 { get() { 1 } set(_) {} }
}

func constrained<T>(value: T) where T <: A & D {}
func constrainedDefault<T>(value: T) where T <: B & A {}

main() {}

// ASSERT: scan-11 "DiagKind": "sema_inherit_prop_mut_conflict",
// ASSERT: scan "Errors": 11,
