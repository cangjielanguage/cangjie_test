// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: lib
// The test-only compilation of foo.sub imports C from its parent package foo.
// (CJNATIVE) EXEC: %compiler %cmp_opt --output-type=staticlib lib/foo.cj -o foo.%middle
// (CJNATIVE) EXEC: %compiler %cmp_opt --import-path . --output-type=staticlib lib/foo_sub.cj -o foo_sub.%middle
// (CJNATIVE) EXEC: %compiler %cmp_opt --test-only --import-path . foo.%middle foo_sub.%middle --save-temps . -j1 --apc=1 %f -o %output
// (Windows and CJNATIVE) EXEC: %llvmDissembler foo.sub$test.bc -o test.ll
// (not Windows and CJNATIVE) EXEC: %llvmDissembler 'foo.sub$test.bc' -o test.ll
// (CJNATIVE) EXEC: %cat test.ll | compare %f
// (CJNATIVE) ASSERT: regex call .*@llvm\.cj\.malloc\.object\(.*@"foo:C\.ti"
// (CJNATIVE) ASSERT: regex-not call .*@llvm\.cj\.malloc\.object\(.*@"foo:C\.ti".*!TrustedSize

package foo.sub
import foo.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
func allocation(): Unit {
    let c = C()
    @Expect(c.value, 1)
}
