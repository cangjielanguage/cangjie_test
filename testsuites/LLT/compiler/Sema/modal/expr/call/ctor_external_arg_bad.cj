// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.

// ERRCHECK: %compiler %local %f -Woff all %diag_json 2>&1

class D { init(this @local!) { exclave {} } }
class O { init(this @local!, d: D @local!) { exclave {} } }
class W { init(this @local!, o: O @local!) { exclave {} } }
func test(o: O @local!) { let w: W @local! = W(o) }
main() {}

// ASSERT: scan "DiagKind": "sema_external_local_arg",
// ASSERT: scan "Line": 10,
// ASSERT: scan "Errors": 1,
