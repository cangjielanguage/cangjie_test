// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: lib
// Item is imported from foo.bar; sibling packages can be compiled separately.
// (CJNATIVE) EXEC: %compiler %cmp_opt --output-type=dylib lib/factory.cj -o libfoo.%dylib_suffix
// (CJNATIVE) EXEC: %compiler %cmp_opt %enableO2 --import-path . --output-type=staticlib --save-temps . -j1 --apc=1 %f
// (CJNATIVE) EXEC: %llvmDissembler foo.baz.bc -o %n.ll
// (CJNATIVE) EXEC: %cat %n.ll 2>&1 | compare %f
// (CJNATIVE) ASSERT: regex call .*@llvm\.cj\.malloc\.object\(.*@"foo\.bar:Item\.ti"
// (CJNATIVE) ASSERT: regex-not call .*@llvm\.cj\.malloc\.object\(.*@"foo\.bar:Item\.ti".*!TrustedSize

package foo.baz
import foo.bar.*

public func make(): Item { makeItem() }
