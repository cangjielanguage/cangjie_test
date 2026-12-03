// LEVEL: 0
// ERRCHECK: %compiler %cmp_opt -O2 %f -o %output %diag_json
// ASSERT: scan-2 parse_conflict_modifier
// ASSERT: scan "Errors": 2,

public private foreign enum ConflictingAccess { Value(Int16) }

foreign internal protected enum ConflictingOrder { Value(Int16) }

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
