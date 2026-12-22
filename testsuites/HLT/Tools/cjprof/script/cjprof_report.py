# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
# 
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import os
import sys
import signal
import subprocess
from optparse import OptionParser
import shlex

REPORT_TIMEOUT = 120
KILL_GRACE = 10

def inputdata_exist(inputfile):
    # Execute error-cases: with inputdata_exist
    if inputfile == "notexist.data":
        with open("cjprof_report.data", "r", encoding="utf-8") as reportfile:
            r = reportfile.readline()
            if 'CJ' not in r:
                sys.exit(1)
            else:
                sys.exit(0)
    else:
        pass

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

def gen_report(inputfile):
    """
    gen_report: get cjprof report
    """
    print("\n  -------- cjprof report {0} > {1} -------- ".format('-i '+inputfile, 'cjprof_report.data'))
    with open('cjprof_report.data', 'w') as f:
        p = subprocess.Popen(['cjprof', 'report', '-i', inputfile], stdout=f)
    try:
        p.wait(timeout=REPORT_TIMEOUT)
    except subprocess.TimeoutExpired:
        print("\n  -------- WARNING: cjprof report did not finish in {0}s, stop it -------- ".format(
            REPORT_TIMEOUT))
    finally:
        # Clean subprocess
        p.kill()
        clean_subprocess(p)
    # Execute error-cases: with inputdata
    inputdata_exist(inputfile)

def gen_flamegraph(inputfile, outputfile):
    """
    gen_flamegraph: get cjprof report flamegraph
    """
    print("\n  -------- cjprof report -F {0} {1} -------- ".format('-i '+inputfile, '-o '+outputfile))
    cmd = "cjprof report -F {0} {1}".format('-i '+inputfile, '-o '+outputfile)
    cmd_list = shlex.split(cmd)
    p = subprocess.Popen(cmd_list, executable=None, start_new_session=True)

    try:
        p.wait(timeout=REPORT_TIMEOUT)
    except subprocess.TimeoutExpired:
        print("\n  -------- WARNING: cjprof report -F did not finish in {0}s, stop it -------- ".format(
            REPORT_TIMEOUT))
    finally:
        p.kill()
        clean_subprocess(p)

if __name__ == "__main__":
    parser = OptionParser()
    parser.add_option("-i", "--input", action = "store", 
                                       dest = "inputfile", 
                                       default = "cjprof.data", 
                                       help = "inputfile record-data")
    parser.add_option("-o", "--output", action = "store",
                                        dest = "outputfile", 
                                        default = "FlameGraph.svg", 
                                        help = "outputfile record-result")

    (options, args) = parser.parse_args()
    gen_report(options.inputfile)
    gen_flamegraph(options.inputfile, options.outputfile)
    
