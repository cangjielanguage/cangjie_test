/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// Regression guard for issue #2103: diagnostics emitted during parallel macro
// expansion must be serialized by EmitDiagnose. Without serialization, the
// assertParentContext failures below lost or interleaved diagnostic output
// when expanded by parallel macro workers.
// NOTE: parallel macro expansion only engages when
// hardware_concurrency()/2 > 1 (usually >=4 logical cores); on 2-core CI
// runners the calls run serially and this test cannot expose the race.
// Default error limit arm for issue #2103: without the 10000 limit override,
// parallel expansion must still stop printing at the default 8 errors while
// reporting all 160 generated errors.
// LEVEL: 2
// DEPENDENCE: define.cj
// EXEC: %compiler %cmp_macro define.cj
// EXEC-PIPE-1: %run_macro %compiler %cmp_opt --error-count-limit=8 %f --parallel-macro-expansion --diagnostic-format=noColor -o %output 2>&1 | compare %f
// ASSERT: scan-8 error: The macro call 'AssertParent' should with the surround code contains a call 'fake'.
// ASSERT: scan 160 errors generated, 8 errors printed.

import define.*

@AssertParent func f0() {}
@AssertParent func f1() {}
@AssertParent func f2() {}
@AssertParent func f3() {}
@AssertParent func f4() {}
@AssertParent func f5() {}
@AssertParent func f6() {}
@AssertParent func f7() {}
@AssertParent func f8() {}
@AssertParent func f9() {}
@AssertParent func f10() {}
@AssertParent func f11() {}
@AssertParent func f12() {}
@AssertParent func f13() {}
@AssertParent func f14() {}
@AssertParent func f15() {}
@AssertParent func f16() {}
@AssertParent func f17() {}
@AssertParent func f18() {}
@AssertParent func f19() {}
@AssertParent func f20() {}
@AssertParent func f21() {}
@AssertParent func f22() {}
@AssertParent func f23() {}
@AssertParent func f24() {}
@AssertParent func f25() {}
@AssertParent func f26() {}
@AssertParent func f27() {}
@AssertParent func f28() {}
@AssertParent func f29() {}
@AssertParent func f30() {}
@AssertParent func f31() {}
@AssertParent func f32() {}
@AssertParent func f33() {}
@AssertParent func f34() {}
@AssertParent func f35() {}
@AssertParent func f36() {}
@AssertParent func f37() {}
@AssertParent func f38() {}
@AssertParent func f39() {}
@AssertParent func f40() {}
@AssertParent func f41() {}
@AssertParent func f42() {}
@AssertParent func f43() {}
@AssertParent func f44() {}
@AssertParent func f45() {}
@AssertParent func f46() {}
@AssertParent func f47() {}
@AssertParent func f48() {}
@AssertParent func f49() {}
@AssertParent func f50() {}
@AssertParent func f51() {}
@AssertParent func f52() {}
@AssertParent func f53() {}
@AssertParent func f54() {}
@AssertParent func f55() {}
@AssertParent func f56() {}
@AssertParent func f57() {}
@AssertParent func f58() {}
@AssertParent func f59() {}
@AssertParent func f60() {}
@AssertParent func f61() {}
@AssertParent func f62() {}
@AssertParent func f63() {}
@AssertParent func f64() {}
@AssertParent func f65() {}
@AssertParent func f66() {}
@AssertParent func f67() {}
@AssertParent func f68() {}
@AssertParent func f69() {}
@AssertParent func f70() {}
@AssertParent func f71() {}
@AssertParent func f72() {}
@AssertParent func f73() {}
@AssertParent func f74() {}
@AssertParent func f75() {}
@AssertParent func f76() {}
@AssertParent func f77() {}
@AssertParent func f78() {}
@AssertParent func f79() {}
@AssertParent func f80() {}
@AssertParent func f81() {}
@AssertParent func f82() {}
@AssertParent func f83() {}
@AssertParent func f84() {}
@AssertParent func f85() {}
@AssertParent func f86() {}
@AssertParent func f87() {}
@AssertParent func f88() {}
@AssertParent func f89() {}
@AssertParent func f90() {}
@AssertParent func f91() {}
@AssertParent func f92() {}
@AssertParent func f93() {}
@AssertParent func f94() {}
@AssertParent func f95() {}
@AssertParent func f96() {}
@AssertParent func f97() {}
@AssertParent func f98() {}
@AssertParent func f99() {}
@AssertParent func f100() {}
@AssertParent func f101() {}
@AssertParent func f102() {}
@AssertParent func f103() {}
@AssertParent func f104() {}
@AssertParent func f105() {}
@AssertParent func f106() {}
@AssertParent func f107() {}
@AssertParent func f108() {}
@AssertParent func f109() {}
@AssertParent func f110() {}
@AssertParent func f111() {}
@AssertParent func f112() {}
@AssertParent func f113() {}
@AssertParent func f114() {}
@AssertParent func f115() {}
@AssertParent func f116() {}
@AssertParent func f117() {}
@AssertParent func f118() {}
@AssertParent func f119() {}
@AssertParent func f120() {}
@AssertParent func f121() {}
@AssertParent func f122() {}
@AssertParent func f123() {}
@AssertParent func f124() {}
@AssertParent func f125() {}
@AssertParent func f126() {}
@AssertParent func f127() {}
@AssertParent func f128() {}
@AssertParent func f129() {}
@AssertParent func f130() {}
@AssertParent func f131() {}
@AssertParent func f132() {}
@AssertParent func f133() {}
@AssertParent func f134() {}
@AssertParent func f135() {}
@AssertParent func f136() {}
@AssertParent func f137() {}
@AssertParent func f138() {}
@AssertParent func f139() {}
@AssertParent func f140() {}
@AssertParent func f141() {}
@AssertParent func f142() {}
@AssertParent func f143() {}
@AssertParent func f144() {}
@AssertParent func f145() {}
@AssertParent func f146() {}
@AssertParent func f147() {}
@AssertParent func f148() {}
@AssertParent func f149() {}
@AssertParent func f150() {}
@AssertParent func f151() {}
@AssertParent func f152() {}
@AssertParent func f153() {}
@AssertParent func f154() {}
@AssertParent func f155() {}
@AssertParent func f156() {}
@AssertParent func f157() {}
@AssertParent func f158() {}
@AssertParent func f159() {}

main() {
    println("unreachable")
}
