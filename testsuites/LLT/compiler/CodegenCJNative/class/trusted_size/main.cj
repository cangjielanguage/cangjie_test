// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: dependency
// EXEC: %compiler %cmp_opt %compile_lib_opt dependency/types.cj -o dependency.%middle
// EXEC: %mkdir tmps
// EXEC: %compiler %cmp_opt %compile_lib_opt %disableAPC %f %save_temps_opt=tmps
// EXEC: %llvmDissembler tmps/sizing.bc -o tmps/%n.ll
// EXEC-PIPE: %cat tmps/%n.ll | compare %f
// ASSERT: regex @llvm\.cj\.malloc\.object\(.*LocalPlain.*!TrustedSize
// ASSERT: regex @llvm\.cj\.malloc\.object\(.*LocalBox<Int64>\.ti.*i32 8\).* !TrustedSize
// ASSERT: regex @llvm\.cj\.malloc\.object\(.*LocalBox<Tuple<Int64,Int64>>\.ti.*i32 16\).* !TrustedSize
// ASSERT: regex @llvm\.cj\.malloc\.object\(.*ImportedPlain
// ASSERT: regex-not @llvm\.cj\.malloc\.object\(.*ImportedPlain.*!TrustedSize
// ASSERT: regex @llvm\.cj\.malloc\.object\(.*ImportedBox
// ASSERT: regex-not @llvm\.cj\.malloc\.object\(.*ImportedBox.*!TrustedSize

package sizing

import sizing.dep.ImportedBox
import sizing.dep.ImportedPlain

public func makeImported(): ImportedPlain { ImportedPlain() }
public func makeImportedBox(): ImportedBox<Int64> { ImportedBox<Int64>() }

public class LocalPlain {}
public class LocalBox<T> {
    public LocalBox(let value: T) {}
}

public func makePlain(): LocalPlain { LocalPlain() }
public func makeBox(): LocalBox<Int64> { LocalBox<Int64>(1) }
public func makePairBox(): LocalBox<(Int64, Int64)> { LocalBox<(Int64, Int64)>((1, 2)) }
