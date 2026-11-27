# -*- coding: utf-8 -*-
import os
import re
import sys
import json
import glob
import shutil
import subprocess

LAB5_ROOT = r"D:\Study\Digital Signal Design\Lab\Lab 5"
STU_LAB8 = os.path.join(LAB5_ROOT, "DSD_Lab8_student", "lab8")
Q_DIR = os.path.join(STU_LAB8, "quartus_de10")
PINS_QSF = r"D:\Study\Digital Signal Design\Lab\Common_Resources\common\DE10_Standard_default.qsf"
PROG_DIR = os.path.join(STU_LAB8, "prog")
QUARTUS_SH = r"C:\altera_lite\25.1std\quartus\bin64\quartus_sh.exe"

os.makedirs(Q_DIR, exist_ok=True)
for dat_file in glob.glob(os.path.join(PROG_DIR, "*.dat")):
    shutil.copy(dat_file, os.path.join(Q_DIR, os.path.basename(dat_file)))

with open(PINS_QSF, "r", encoding="utf-8") as f:
    pins_qsf = f.read()

base_rtl = [
    "adder.v", "alu.v", "aludec.v", "controller.v", "datapath.v", "dmem.v",
    "flopenr.v", "imem.v", "maindec.v", "mips.v", "mux2.v", "regfile.v",
    "signext.v", "sl2.v"
]

exp6_shared_rtl = [
    "adder.v", "alu.v", "dmem.v", "flopenr.v", "imem.v", "mux2.v", "regfile.v", "sl2.v"
]
exp6_files = [
    "aludec.v", "controller.v", "datapath.v", "immext.v", "maindec.v", "mips.v"
]

def write_qsf(exp_idx):
    top_entity = f"lab5_e{exp_idx}_top_de10"
    lines = [
        pins_qsf.strip(),
        "",
        "# ============================================================================",
        f"# Lab 5 (Single-Cycle MIPS) DE10-Standard Experiment {exp_idx}",
        "# ============================================================================",
        "set_global_assignment -name NUM_PARALLEL_PROCESSORS ALL",
        f"set_global_assignment -name TOP_LEVEL_ENTITY {top_entity}",
        "set_global_assignment -name SDC_FILE ../board/lab8.sdc",
        "set_global_assignment -name VERILOG_FILE ../board/lab8_board.v",
        f"set_global_assignment -name VERILOG_FILE ../board/{top_entity}.v",
    ]
    if exp_idx < 6:
        for rf in base_rtl:
            lines.append(f"set_global_assignment -name VERILOG_FILE ../rtl/{rf}")
    else:
        for rf in exp6_shared_rtl:
            lines.append(f"set_global_assignment -name VERILOG_FILE ../rtl/{rf}")
        for ef in exp6_files:
            lines.append(f"set_global_assignment -name VERILOG_FILE ../exp6/{ef}")

    with open(os.path.join(Q_DIR, "lab5_de10.qsf"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")

def parse_reports():
    data = {}
    fit_sum = os.path.join(Q_DIR, "lab5_de10.fit.summary")
    map_sum = os.path.join(Q_DIR, "lab5_de10.map.summary")
    sta_rpt = os.path.join(Q_DIR, "lab5_de10.sta.rpt")

    for key_name, path in [("fit_summary", fit_sum), ("map_summary", map_sum)]:
        if os.path.exists(path):
            with open(path, "r", encoding="utf-8", errors="replace") as f:
                data[key_name] = f.read().strip()

    if os.path.exists(fit_sum):
        txt = data["fit_summary"]
        for field in ["Logic utilization (in ALMs)", "Total registers", "Total pins", "Total block memory bits", "Total RAM Blocks"]:
            m = re.search(rf"{re.escape(field)}\s*:\s*(.+)", txt)
            if m:
                clean_field = field.lower().replace(" ", "_").replace("(", "").replace(")", "")
                data[clean_field] = m.group(1).strip()

    if os.path.exists(sta_rpt):
        with open(sta_rpt, "r", encoding="utf-8", errors="replace") as f:
            sta_txt = f.read()
        m_fmax = re.search(r";\s*([\d\.]+)\s*MHz\s*;\s*([\d\.]+)\s*MHz\s*;\s*CLOCK_50", sta_txt)
        if m_fmax:
            data["fmax_mhz"] = m_fmax.group(1) + " MHz"
    return data

metrics_file = os.path.join(LAB5_ROOT, "quartus_metrics_lab5_de10.json")
metrics = {}
if os.path.exists(metrics_file):
    try:
        with open(metrics_file, "r", encoding="utf-8") as f:
            metrics = json.load(f)
    except Exception:
        metrics = {}

targets = [int(x) for x in sys.argv[1:]] if len(sys.argv) > 1 else list(range(1, 7))

for i in targets:
    top = f"lab5_e{i}_top_de10"
    write_qsf(i)
    print(f"Compiling Lab 5 e{i} ({top})...", flush=True)
    proc = subprocess.run([QUARTUS_SH, "--flow", "compile", "lab5_de10"], cwd=Q_DIR, capture_output=True, text=True)
    sof_src = os.path.join(Q_DIR, "lab5_de10.sof")
    sof_dst = os.path.join(LAB5_ROOT, f"lab5_e{i}_de10.sof")
    if proc.returncode != 0 or not os.path.exists(sof_src):
        print(f"[ERROR] Compilation failed for {top}!")
        print(proc.stdout[-2500:])
        sys.exit(1)
    shutil.copy(sof_src, sof_dst)
    m = parse_reports()
    metrics[f"e{i}"] = m
    with open(metrics_file, "w", encoding="utf-8") as f:
        json.dump(metrics, f, indent=2)
    print(f"[OK] e{i} compiled -> ALMs: {m.get('logic_utilization_in_alms')} | Regs: {m.get('total_registers')} | Fmax: {m.get('fmax_mhz', 'N/A')}", flush=True)
