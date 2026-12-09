/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

#ifdef __linux__
#define _GNU_SOURCE
#include <errno.h>
#include <signal.h>
#endif

#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "runtime_api_test.h"

#ifdef __linux__
struct SignalAction {
    bool (*saSignalAction)(int, siginfo_t*, void*);
    sigset_t scMask;
    uint64_t scFlags;
};

void AddHandlerToSignalStack(int signal, struct SignalAction* action);
void RemoveHandlerFromSignalStack(int signal, bool (*handler)(int, siginfo_t*, void*));

static volatile sig_atomic_t signalStage;

static void RecordInfo(int sig, siginfo_t* info, void* context)
{
    signalStage = sig == SIGFPE && info != NULL && context != NULL ? 3 : -1;
}

static bool PassSignal(int sig, siginfo_t* info, void* context)
{
    RecordInfo(sig, info, context);
    return false;
}

static bool ConsumeSignal(int sig, siginfo_t* info, void* context)
{
    sigset_t mask;
    assert(sigprocmask(SIG_SETMASK, NULL, &mask) == 0);
    signalStage = signalStage == 3 && sig == SIGFPE && info != NULL && context != NULL ? 2 : -1;
    return true;
}

static void CheckSignalStack(void)
{
    struct SignalAction handler = {.saSignalAction = ConsumeSignal};
    assert(sigemptyset(&handler.scMask) == 0);
    AddHandlerToSignalStack(SIGFPE, &handler);
    handler.saSignalAction = PassSignal;
    AddHandlerToSignalStack(SIGFPE, &handler);
    assert(raise(SIGFPE) == 0);
    printf("signal chain: %d\n", (int)signalStage);
    RemoveHandlerFromSignalStack(SIGFPE, PassSignal);
    RemoveHandlerFromSignalStack(SIGFPE, PassSignal);
    RemoveHandlerFromSignalStack(SIGFPE, ConsumeSignal);

    struct sigaction saved, action = {.sa_sigaction = RecordInfo, .sa_flags = SA_SIGINFO | SA_NODEFER};
    assert(sigemptyset(&action.sa_mask) == 0);
    assert(sigaction(SIGFPE, NULL, &saved) == 0);
    assert(sigaction(SIGFPE, &action, NULL) == 0 && raise(SIGFPE) == 0);
    printf("signal info: %d\n", (int)signalStage);

    assert(signal(SIGFPE, SIG_IGN) != SIG_ERR);
    signalStage = 0;
    assert(raise(SIGFPE) == 0);
    printf("signal ignored: %d\n", (int)signalStage);
    action = (struct sigaction){.sa_handler = SIG_IGN};
    assert(sigemptyset(&action.sa_mask) == 0);
    assert(sigaction(SIGSEGV, &action, NULL) == 0 && raise(SIGSEGV) == 0);

    sigset_t mask, current;
    assert(sigemptyset(&mask) == 0 && sigaddset(&mask, SIGFPE) == 0);
    assert(sigprocmask(SIG_BLOCK, &mask, NULL) == 0 && sigprocmask(SIG_SETMASK, NULL, &current) == 0);
    printf("managed signal masked: %d\n", sigismember(&current, SIGFPE));
    assert(sigprocmask(SIG_SETMASK, &mask, NULL) == 0 && sigprocmask(SIG_UNBLOCK, &mask, NULL) == 0);

    const int invalidSignals[] = {0, NSIG};
    for (size_t i = 0; i < sizeof(invalidSignals) / sizeof(invalidSignals[0]); ++i) {
        assert(sigaction(invalidSignals[i], NULL, &saved) == -1 && errno == EINVAL);
        assert(signal(invalidSignals[i], SIG_IGN) == SIG_ERR && errno == EINVAL);
    }
    assert(signal(SIGKILL, SIG_IGN) == SIG_ERR && errno == EINVAL);
}
#endif

static void* NeverExecutedTask(void* arg)
{
    return arg;
}

static void ExpectInvalidConfig(struct RuntimeParam* param)
{
    assert(InitCJRuntime(param) == E_ARGS);
    memset(param, 0, sizeof(*param));
    param->logParam.logLevel = RTLOG_OFF;
}

int main(void)
{
    struct RuntimeParam param = {0};
    param.logParam.logLevel = RTLOG_OFF;

    assert(FiniCJRuntime() == E_FAILED);
    assert(SetCJCommandLineArgs(0, NULL) == E_FAILED);
    assert(InitUIScheduler() == NULL);
    assert(RunUIScheduler(1) == E_FAILED);
    assert(RunCJTask(NeverExecutedTask, NULL) == NULL);
    assert(InitCJLibrary("missing.dylib") == E_ARGS);
    assert(LoadCJLibrary(NULL) == E_ARGS);
    assert(LoadCJLibrary("missing-runtime-api-library.dylib") == E_ARGS);
    assert(FindCJSymbol(NULL, "symbol") == NULL);
    assert(FindCJSymbol("missing.dylib", NULL) == NULL);
    assert(UnloadCJLibrary(NULL) == E_ARGS);
    assert(UnloadCJLibrary("missing-runtime-api-library.dylib") == E_ARGS);

    param.coParam.coStackSize = 1;
    ExpectInvalidConfig(&param);
    param.coParam.coStackSize = 1024U * 1024U + 1U;
    ExpectInvalidConfig(&param);
    param.heapParam.heapSize = 1;
    ExpectInvalidConfig(&param);
    param.heapParam.regionSize = 1;
    ExpectInvalidConfig(&param);
    param.heapParam.regionSize = 2049;
    ExpectInvalidConfig(&param);
    param.heapParam.exemptionThreshold = -0.1;
    ExpectInvalidConfig(&param);
    param.heapParam.heapUtilization = -0.1;
    ExpectInvalidConfig(&param);
    param.gcParam.garbageThreshold = -0.1;
    ExpectInvalidConfig(&param);
    param.gcParam.garbageThreshold = 1.1;
    ExpectInvalidConfig(&param);

    param.heapParam.regionSize = 128;
    param.heapParam.heapSize = 64U * 1024U;
    param.heapParam.exemptionThreshold = 0.7;
    param.heapParam.heapUtilization = 0.75;
    param.heapParam.heapGrowth = 0.2;
    param.heapParam.allocationRate = 2048.0;
    param.heapParam.allocationWaitTime = 2000;
    param.gcParam.gcThreshold = 32U * 1024U;
    param.gcParam.garbageThreshold = 0.6;
    param.gcParam.gcInterval = 100;
    param.gcParam.backupGCInterval = 10;
    param.gcParam.gcThreads = 2;
    param.coParam.thStackSize = 1024;
    param.coParam.coStackSize = 128;
    param.coParam.processorNum = 2;

    assert(InitCJRuntime(&param) == E_OK);
    assert(InitCJRuntime(&param) == E_OK);

    const char* args[] = {"runtime_api_validation", "argument"};
    assert(SetCJCommandLineArgs(0, args) == E_OK);
    assert(SetCJCommandLineArgs(1, NULL) == E_OK);
    assert(SetCJCommandLineArgs(2, args) == E_OK);

#ifdef __linux__
    CheckSignalStack();
#endif
    assert(FiniCJRuntime() == E_OK);
    assert(FiniCJRuntime() == E_OK);
    assert(InitCJRuntime(&param) == E_FAILED);
    assert(RunCJTask(NeverExecutedTask, NULL) == NULL);

    puts("runtime api validation pass");
    return 0;
}
