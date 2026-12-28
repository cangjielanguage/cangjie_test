// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %f -o %output

public class RT <: ForeignRuntime<RT> {
    public static func memberAccess(_: Extern<RT>, _: String): Extern<RT> { Extern<RT>(0) }
    public static func indexedAccess(_: Extern<RT>, _: Any): Extern<RT> { Extern<RT>(0) }
    public static func memberUpdate(_: Extern<RT>, _: String, _: Any): Unit {}
    public static func indexedUpdate(_: Extern<RT>, _: Any, _: Any): Unit {}
    public static func functionCall(_: Extern<RT>, _: Array<Any>): Extern<RT> { Extern<RT>(0) }
    public static func fromExtern<R>(_: Extern<RT>): R { throw ExternConversionException("ni") }
    public static func toExtern<R>(v: R): Extern<RT> { Extern<RT>(v) }
}

func f(arr: Array<Extern<RT>>) { println(arr.size) }

main() {
    let g: (Array<Extern<RT>>) -> Unit = f
    g(None)
}

// ASSERT: scan-1 error: generic type should be used with type argument
// ASSERT: scan-1 ==> variadic_err_enum_function_value.cj:23:7:
// ASSERT: scan-1 1 error generated, 1 error printed.
