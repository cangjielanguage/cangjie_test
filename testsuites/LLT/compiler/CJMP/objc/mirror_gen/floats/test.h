/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

struct S {
    __fp16 x1;
    float x2;
    double x3;
    long double x4;
    float _Complex x5;
    double _Complex x6;
    long double _Complex x7;
};

float f2(float x);
double f3(double x);
long double f4(long double x);
float _Complex f5(float _Complex x);
double _Complex f6(double _Complex x);
long double _Complex f7(long double _Complex x);

@interface M {
    __fp16 x1;
    float x2;
    double x3;
    long double x4;
    float _Complex x5;
    double _Complex x6;
    long double _Complex x7;
}

- (float)f2:(float)x;
- (double)f3:(double)x;
- (long double)f4:(long double)x;
- (float _Complex)f5:(float _Complex)x;
- (double _Complex)f6:(double _Complex)x;
- (long double _Complex)f7:(long double _Complex)x;
@end
