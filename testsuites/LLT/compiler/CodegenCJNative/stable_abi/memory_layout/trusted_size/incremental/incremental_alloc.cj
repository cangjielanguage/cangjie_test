// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (CJNATIVE) EXEC: %compiler %cmp_opt --experimental --incremental-compile --output-type=staticlib --save-temps . -j1 --apc=1 %f
// (CJNATIVE) EXEC: %llvmDissembler incremental_alloc.bc -o %n.ll
// (CJNATIVE) EXEC: %cat %n.ll | compare %f
// (CJNATIVE) ASSERT: regex call .*@llvm\.cj\.malloc\.object\(.*Plain
// (CJNATIVE) ASSERT: regex-not call .*@llvm\.cj\.malloc\.object\(.*Plain.*!TrustedSize
// (CJNATIVE) ASSERT: regex call .*@llvm\.cj\.malloc\.object\(.*Box
// (CJNATIVE) ASSERT: regex-not call .*@llvm\.cj\.malloc\.object\(.*Box.*!TrustedSize

package incremental_alloc

public class Plain {}
public class Box<T> {
    public Box(public let value: T) {}
}

public func makePlain(): Plain { Plain() }
public func makeBox(): Box<Int64> { Box<Int64>(1) }
