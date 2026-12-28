// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %enableEH %cmp_opt %f -o %output %diag_json
// ASSERT: scan parse_unexpected_expected_found
// ASSERT: scan-not sema_command_handle_type_error

class R <: Resource {
    public func isClosed(): Bool { true }
    public func close(): Unit {}
}

main(): Unit {
    try (r = R()) {
    } handle (e: Int64) {
    }
}
