# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
# 
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import os
import sys
import time
import signal
import subprocess
from subprocess import check_output
from optparse import OptionParser
import shlex

RECORD_TIMEOUT = 180
RUN_BUDGET = 540
KILL_GRACE = 10

def sampling_exit(samplingfreq, subprocess):
    # Execute error-cases: with samplingfreq
    if int(samplingfreq) <= 0:
        sys.exit(1)

def stop_process_group(p, sig):
    try:
        os.killpg(p.pid, sig)
    except (ProcessLookupError, PermissionError):
        pass

def clean_subprocess(p):
    """
    clean_subprocess: SIGTERM the whole process group, then SIGKILL survivors
    """
    stop_process_group(p, signal.SIGTERM)
    try:
        p.wait(timeout=KILL_GRACE)
        return
    except subprocess.TimeoutExpired:
        pass
    stop_process_group(p, signal.SIGKILL)
    p.kill()
    try:
        p.wait(timeout=KILL_GRACE)
    except subprocess.TimeoutExpired:
        print("ERROR: process {0} still alive after SIGKILL".format(p.pid))

def check_record_data(outputfile):
    if os.path.isfile(outputfile) and os.path.getsize(outputfile) > 0:
        print("\n -------- record-data {0} generated, size {1} -------- \n".format(
            outputfile, os.path.getsize(outputfile)))
    else:
        print("\n -------- WARNING: record-data {0} is missing or empty -------- \n".format(outputfile))

def recording_launch(samplingfreq, inputfile, outputfile, run_env):
    """
    recording_launch: launch-mode to record report
    """
    print("\n -------- cjprof record {0} {1} {2} -------- \n".format(inputfile, '-f ' + str(samplingfreq),
                                                                     '-o ' + outputfile))
    pwd = os.environ.get('PASSWORD', '')
    cangjie_home = os.environ['CANGJIE_HOME']
    cmd = "cjprof record {0} {1} {2}".format(inputfile, '-f ' + str(samplingfreq), '-o ' + outputfile)
    cmd = f'echo {pwd} | sudo -S bash -c "source {cangjie_home}/envsetup.sh ; {cmd}"'
    print(f'cmd = {cmd}')
    if "cjnative" not in run_env:
        print("ERROR: run_env '{0}' does not support cjnative".format(run_env))
        sys.exit(1)
    p = subprocess.Popen(
        cmd,
        shell=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        start_new_session=True)

    forced_stop = False
    try:
        # Execute error-cases: with samplingfreq
        if samplingfreq != "max": sampling_exit(samplingfreq, p)
        p.communicate(timeout=RUN_BUDGET)
    except subprocess.TimeoutExpired:
        forced_stop = True
        print("\n -------- WARNING: cjprof record did not finish in {0}s, stop it -------- \n".format(
            RUN_BUDGET))
    finally:
        # clean subprocess
        p.kill()
        clean_subprocess(p)
    if forced_stop:
        print("\n -------- ERROR: cjprof record did not exit on time, record-data may be incomplete -------- \n")
        sys.exit(1)
    check_record_data(outputfile)

if __name__ == "__main__":
    parser = OptionParser()
    parser.add_option("-f", "--freq", action="store",
                      dest="samplingfreq",
                      default=1000,
                      help="cjprof-record sampling frequency")
    parser.add_option("-i", "--input", action="store",
                      dest="inputfile",
                      help="inputfile compile-result")
    parser.add_option("-o", "--output", action="store",
                      dest="outputfile",
                      default="cjprof.data",
                      help="outputfile record-result")
    parser.add_option("-p", "--pid", action="store",
                      dest="pid",
                      default=False,
                      help="pid you want to attach")
    (options, args) = parser.parse_args()
    run_env = sys.argv[5]
    recording_launch(options.samplingfreq, options.inputfile, options.outputfile, run_env)
