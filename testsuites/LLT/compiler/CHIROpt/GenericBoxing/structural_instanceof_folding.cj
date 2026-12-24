// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableFuncInlining %dumpCHIRDebug -Woff all --output-type=staticlib %f
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_FunctionInline.chirtxt "Func @_CN7default14uncertainTuple" | compare %f --assert_flag=ASSERT_TUPLE
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_FunctionInline.chirtxt "Func @_CN7default17uncertainFunction" | compare %f --assert_flag=ASSERT_FUNCTION
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_FunctionInline.chirtxt "Func @_CN7default12certainTuple" | compare %f --assert_flag=ASSERT_TRUE
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_FunctionInline.chirtxt "Func @_CN7default15certainFunction" | compare %f --assert_flag=ASSERT_TRUE
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_FunctionInline.chirtxt "Func @_CN7default13primitiveTrue" | compare %f --assert_flag=ASSERT_TRUE
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_FunctionInline.chirtxt "Func @_CN7default14primitiveFalse" | compare %f --assert_flag=ASSERT_FALSE
// ASSERT_TUPLE: scan InstanceOf(
// ASSERT_TUPLE: scan Tuple(Class-_CN7default3SubE&,Int64)
// ASSERT_FUNCTION: scan InstanceOf(
// ASSERT_FUNCTION: scan () -> Class-_CN7default3SubE&
// ASSERT_TRUE: scan Constant(true)
// ASSERT_TRUE: scan-not InstanceOf(
// ASSERT_FALSE: scan Constant(false)
// ASSERT_FALSE: scan-not InstanceOf(

public open class Base {}
public class Sub <: Base {}

func isSubTuple<T>(value: T): Bool { value is (Sub, Int64) }
func isSubFunction<T>(value: T): Bool { value is () -> Sub }
func isBaseTuple<T>(value: T): Bool { value is (Base, Int64) }
func isBaseFunction<T>(value: T): Bool { value is () -> Base }
func isInteger<T>(value: T): Bool { value is Int64 }

public func uncertainTuple(value: (Base, Int64)): Bool {
    isSubTuple(value)
}
public func uncertainFunction(value: () -> Base): Bool {
    isSubFunction(value)
}
public func certainTuple(value: (Sub, Int64)): Bool {
    isBaseTuple(value)
}
public func certainFunction(value: () -> Sub): Bool {
    isBaseFunction(value)
}
public func primitiveTrue(value: Int64): Bool {
    isInteger(value)
}
public func primitiveFalse(value: Bool): Bool {
    isInteger(value)
}
