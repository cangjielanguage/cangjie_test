// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

class C { init(this @local!) { exclave {} } }
func outer(value: C @local!) { func inner(arg!: C @local! = value) {}; inner() }
main() {}

// ASSERT: scan "DiagKind": "sema_bad_capture_local",
// ASSERT: scan "Line": 8,
// ASSERT: scan "Errors": 1,
