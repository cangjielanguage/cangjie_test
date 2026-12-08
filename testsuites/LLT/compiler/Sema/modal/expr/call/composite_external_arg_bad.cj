// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

func take(value: String @local!) {}
func test(flag: Bool, value: String @local!) {
    let local: String @local! = "local"
    take(if (flag) { local } else { value })
    take(match (flag) { case true => local; case false => value })
    take(try { local } catch (_: Exception) { value })
}
main() {}

// ASSERT: scan-3 "DiagKind": "sema_mismatched_types",
// ASSERT: scan "Errors": 3,
