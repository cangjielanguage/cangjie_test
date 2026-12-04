// LEVEL: 0
// ERRCHECK: %compiler %cmp_opt -O2 %f -o %output %diag_json
// ASSERT: scan-not parse_conflict_modifier
// ASSERT: scan-not parse_illegal_modifier_in_scope
// ASSERT: scan-5 sema_unexpected_wrapper

// The parser accepts these declarations on every target and mode. The remaining
// errors are Sema rejections of foreign enums on the Linux target.
public foreign enum BeforeAccess { Value(Int16) }

foreign public enum PublicAfter { Value(Int16) }

foreign private enum PrivateAfter { Value(Int16) }

foreign internal enum InternalAfter { Value(Int16) }

foreign {
    protected enum InBlock { Value(Int16) }
}

main(): Int64 {
    0
}

// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
