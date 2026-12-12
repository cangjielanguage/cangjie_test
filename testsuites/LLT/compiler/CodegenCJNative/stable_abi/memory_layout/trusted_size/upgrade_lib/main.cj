// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: foo_v1.cj foo_v2.cj
// End-to-end check for cross-module allocations after a binary compatible library upgrade:
// the caller is built against foo v1, then libfoo is replaced by v2 (C gained 8 fields)
// without rebuilding the caller. Because the caller is another module, the allocation must
// read the size from the TypeInfo at run time; using the compile-time size corrupts memory.
// (CJNATIVE) EXEC: %compiler %cmp_opt %enableO2 --output-type=dylib foo_v1.cj -o libfoo.%dylib_suffix
// (CJNATIVE) EXEC: %compiler %cmp_opt %enableO2 --import-path . -L . -lfoo --save-temps . -j1 --apc=1 %f -o %output
// --save-temps names the bitcode after the compiled package ("foobar"), not after the case file.
// (CJNATIVE) EXEC: %llvmDissembler foobar.bc -o caller.ll
// (CJNATIVE) EXEC: %cat caller.ll | compare %f --assert_flag=ASSERT_CALLER_IR
// ASSERT_CALLER_IR: regex call .*@llvm\.cj\.malloc\.object\(.*@"foo:C\.ti"
// ASSERT_CALLER_IR: regex-not call .*@llvm\.cj\.malloc\.object\(.*@"foo:C\.ti".*!TrustedSize
// (CJNATIVE) EXEC: %compiler %cmp_opt %enableO2 --output-type=dylib foo_v2.cj -o libfoo.%dylib_suffix
// (CJNATIVE) RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: regex ^t=94371000$

package foobar
import foo.*
import std.collection.*

main() {
    var t = 0
    let arr = ArrayList<C>()
    for (_ in 0..200) {
        let c = make()
        let d = make()
        t += c.sum() + d.sum()
        arr.add(c)
    }
    for (c in arr) {
        t += c.sum()
    }
    println("t=${t}")
}
