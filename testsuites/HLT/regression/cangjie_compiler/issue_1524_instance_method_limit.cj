/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -Woff unused -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan m253 = 0

// Issue 1524: an instance method stores the receiver, the explicit parameters,
// and the return type. 253 explicit parameters use 255 type-argument slots.

class C {
    func m(a0: Int64, a1: Int64, a2: Int64, a3: Int64, a4: Int64, a5: Int64, a6: Int64, a7: Int64, a8: Int64, a9: Int64, a10: Int64, a11: Int64, a12: Int64, a13: Int64, a14: Int64, a15: Int64, a16: Int64, a17: Int64, a18: Int64, a19: Int64, a20: Int64, a21: Int64, a22: Int64, a23: Int64, a24: Int64, a25: Int64, a26: Int64, a27: Int64, a28: Int64, a29: Int64, a30: Int64, a31: Int64, a32: Int64, a33: Int64, a34: Int64, a35: Int64, a36: Int64, a37: Int64, a38: Int64, a39: Int64, a40: Int64, a41: Int64, a42: Int64, a43: Int64, a44: Int64, a45: Int64, a46: Int64, a47: Int64, a48: Int64, a49: Int64, a50: Int64, a51: Int64, a52: Int64, a53: Int64, a54: Int64, a55: Int64, a56: Int64, a57: Int64, a58: Int64, a59: Int64, a60: Int64, a61: Int64, a62: Int64, a63: Int64, a64: Int64, a65: Int64, a66: Int64, a67: Int64, a68: Int64, a69: Int64, a70: Int64, a71: Int64, a72: Int64, a73: Int64, a74: Int64, a75: Int64, a76: Int64, a77: Int64, a78: Int64, a79: Int64, a80: Int64, a81: Int64, a82: Int64, a83: Int64, a84: Int64, a85: Int64, a86: Int64, a87: Int64, a88: Int64, a89: Int64, a90: Int64, a91: Int64, a92: Int64, a93: Int64, a94: Int64, a95: Int64, a96: Int64, a97: Int64, a98: Int64, a99: Int64, a100: Int64, a101: Int64, a102: Int64, a103: Int64, a104: Int64, a105: Int64, a106: Int64, a107: Int64, a108: Int64, a109: Int64, a110: Int64, a111: Int64, a112: Int64, a113: Int64, a114: Int64, a115: Int64, a116: Int64, a117: Int64, a118: Int64, a119: Int64, a120: Int64, a121: Int64, a122: Int64, a123: Int64, a124: Int64, a125: Int64, a126: Int64, a127: Int64, a128: Int64, a129: Int64, a130: Int64, a131: Int64, a132: Int64, a133: Int64, a134: Int64, a135: Int64, a136: Int64, a137: Int64, a138: Int64, a139: Int64, a140: Int64, a141: Int64, a142: Int64, a143: Int64, a144: Int64, a145: Int64, a146: Int64, a147: Int64, a148: Int64, a149: Int64, a150: Int64, a151: Int64, a152: Int64, a153: Int64, a154: Int64, a155: Int64, a156: Int64, a157: Int64, a158: Int64, a159: Int64, a160: Int64, a161: Int64, a162: Int64, a163: Int64, a164: Int64, a165: Int64, a166: Int64, a167: Int64, a168: Int64, a169: Int64, a170: Int64, a171: Int64, a172: Int64, a173: Int64, a174: Int64, a175: Int64, a176: Int64, a177: Int64, a178: Int64, a179: Int64, a180: Int64, a181: Int64, a182: Int64, a183: Int64, a184: Int64, a185: Int64, a186: Int64, a187: Int64, a188: Int64, a189: Int64, a190: Int64, a191: Int64, a192: Int64, a193: Int64, a194: Int64, a195: Int64, a196: Int64, a197: Int64, a198: Int64, a199: Int64, a200: Int64, a201: Int64, a202: Int64, a203: Int64, a204: Int64, a205: Int64, a206: Int64, a207: Int64, a208: Int64, a209: Int64, a210: Int64, a211: Int64, a212: Int64, a213: Int64, a214: Int64, a215: Int64, a216: Int64, a217: Int64, a218: Int64, a219: Int64, a220: Int64, a221: Int64, a222: Int64, a223: Int64, a224: Int64, a225: Int64, a226: Int64, a227: Int64, a228: Int64, a229: Int64, a230: Int64, a231: Int64, a232: Int64, a233: Int64, a234: Int64, a235: Int64, a236: Int64, a237: Int64, a238: Int64, a239: Int64, a240: Int64, a241: Int64, a242: Int64, a243: Int64, a244: Int64, a245: Int64, a246: Int64, a247: Int64, a248: Int64, a249: Int64, a250: Int64, a251: Int64, a252: Int64): Int64 { a0 }
}

main() {
    println("m253 = ${C().m(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)}")
}
