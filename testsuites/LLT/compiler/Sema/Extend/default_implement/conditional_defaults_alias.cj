// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f --cfg="kind=valid" -o %output
// EXEC-PIPE-1: %compiler %cmp_opt %f --cfg="kind=conflict" -o %output 2>&1 | compare %f
// ASSERT: scan-1 causes ambiguous function 'f'
// ASSERT: scan-1 1 error generated
// ASSERT: scan func check

public interface Foo {}
public interface Bar {}
public class Both <: Foo & Bar {}
public interface R { func f(): Int64 }
public interface I <: R { func f(): Int64 { 1 } }
public interface J <: R { func f(): Int64 { 2 } }
public class A<T> { public init() {} }
extend<T> A<T> <: I where T <: Foo {}
extend<T> A<T> <: J where T <: Bar {}
public class Only <: Foo {}
type Alias<T> = A<T>

// A generic alias is valid. Check the concrete receiver once its argument is known.
@When[kind == "valid"]
func check(_: Alias<Only>) {}
@When[kind == "conflict"]
func check(_: Alias<Both>) {}

main() {}
