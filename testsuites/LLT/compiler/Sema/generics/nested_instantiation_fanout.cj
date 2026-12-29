// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f --cfg="layout=single" -o %output
// EXEC: %compiler %cmp_opt %f --cfg="layout=split" -o %output

// Each signature reaches a different use of H. Expanding the other method bodies
// again at each use would enumerate permutations of all ten wrappers.
class S {}
class H<T> {}
class W0<T> {}
class K0<T> { func run(): Unit { let _ = H<W0<T>>().m } }
class W1<T> {}
class K1<T> { func run(): Unit { let _ = H<W1<T>>().m } }
class W2<T> {}
class K2<T> { func run(): Unit { let _ = H<W2<T>>().m } }
class W3<T> {}
class K3<T> { func run(): Unit { let _ = H<W3<T>>().m } }
class W4<T> {}
class K4<T> { func run(): Unit { let _ = H<W4<T>>().m } }
class W5<T> {}
class K5<T> { func run(): Unit { let _ = H<W5<T>>().m } }
class W6<T> {}
class K6<T> { func run(): Unit { let _ = H<W6<T>>().m } }
class W7<T> {}
class K7<T> { func run(): Unit { let _ = H<W7<T>>().m } }
class W8<T> {}
class K8<T> { func run(): Unit { let _ = H<W8<T>>().m } }
class W9<T> {}
class K9<T> { func run(): Unit { let _ = H<W9<T>>().m } }

@When[layout == "single"]
extend<U> H<U> {
    func m(): Unit {}
    func k0(): K0<U> { K0<U>() }
    func k1(): K1<U> { K1<U>() }
    func k2(): K2<U> { K2<U>() }
    func k3(): K3<U> { K3<U>() }
    func k4(): K4<U> { K4<U>() }
    func k5(): K5<U> { K5<U>() }
    func k6(): K6<U> { K6<U>() }
    func k7(): K7<U> { K7<U>() }
    func k8(): K8<U> { K8<U>() }
    func k9(): K9<U> { K9<U>() }
}

// Splitting the declarations must not bypass the guard on H.
@When[layout == "split"]
extend<U> H<U> { func m(): Unit {} }
@When[layout == "split"]
extend<U> H<U> { func k0(): K0<U> { K0<U>() } }
@When[layout == "split"]
extend<U> H<U> { func k1(): K1<U> { K1<U>() } }
@When[layout == "split"]
extend<U> H<U> { func k2(): K2<U> { K2<U>() } }
@When[layout == "split"]
extend<U> H<U> { func k3(): K3<U> { K3<U>() } }
@When[layout == "split"]
extend<U> H<U> { func k4(): K4<U> { K4<U>() } }
@When[layout == "split"]
extend<U> H<U> { func k5(): K5<U> { K5<U>() } }
@When[layout == "split"]
extend<U> H<U> { func k6(): K6<U> { K6<U>() } }
@When[layout == "split"]
extend<U> H<U> { func k7(): K7<U> { K7<U>() } }
@When[layout == "split"]
extend<U> H<U> { func k8(): K8<U> { K8<U>() } }
@When[layout == "split"]
extend<U> H<U> { func k9(): K9<U> { K9<U>() } }

main() { let _ = H<S>() }
