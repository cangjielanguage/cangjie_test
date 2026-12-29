// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: lib.cj
// EXEC-PIPE-1: %compiler %cmp_opt --output-type=staticlib --cfg="kind=function" lib.cj %f -o libmylib.a 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt --output-type=staticlib --cfg="kind=caller" lib.cj %f -o libmylib.a 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt --output-type=staticlib --cfg="kind=class" lib.cj %f -o libmylib.a 2>&1 | compare %f
// EXEC: %compiler %cmp_opt --output-type=staticlib --cfg="kind=valid" lib.cj %f -o libmylib.a
// ASSERT: scan-1 causes ambiguous function 'f'
// ASSERT: scan-1 1 error generated
// ASSERT: scan bounded_defaults.cj:

package mylib

// Both extensions apply before a consumer supplies a concrete argument.
@When[kind == "caller"]
public func useBoth(): R { g<Both>() }

@When[kind == "function" || kind == "caller"]
public func g<T>(): R where T <: Foo & Bar { A<T>() }

@When[kind == "class"]
public class K<T> where T <: Foo & Bar {
    public func g(): R { A<T>() }
}

type Alias<T> = A<T>
public class OnlyFoo <: Foo {}
public func oneBound<T>(): I where T <: Foo { A<T>() }
public func concrete(): I { Alias<OnlyFoo>() }
