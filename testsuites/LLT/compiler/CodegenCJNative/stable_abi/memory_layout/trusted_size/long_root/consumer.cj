// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: lib
// (CJNATIVE) EXEC: %compiler %cmp_opt --output-type=dylib lib/factory.cj -o libfoobar.%dylib_suffix
// (CJNATIVE) EXEC: %compiler %cmp_opt %enableO2 --import-path . --output-type=staticlib --save-temps . -j1 --apc=1 %f
// (CJNATIVE) EXEC: %llvmDissembler foo.bc -o %n.ll
// (CJNATIVE) EXEC: %cat %n.ll 2>&1 | compare %f
// (CJNATIVE) ASSERT: regex call .*@llvm\.cj\.malloc\.object\(.*@"foobar:Item\.ti"
// (CJNATIVE) ASSERT: regex-not call .*@llvm\.cj\.malloc\.object\(.*@"foobar:Item\.ti".*!TrustedSize

package foo
import foobar.*

public func make(): Item { makeItem() }
