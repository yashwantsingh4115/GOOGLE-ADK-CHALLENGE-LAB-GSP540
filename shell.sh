#!/usr/bin/env python3
"""
GOOGLE SKILLS LABS AUTOMATOR — FULL ANIMATED CYBER-EDITION (CROSS-PLATFORM)
Windows + Cloud Shell • Live Telemetry • Auto API Enable • BigLake + AI Fallback
Made by: Yashwant Singh (@yashwantsingh4115)
LinkedIn : https://www.linkedin.com/in/yashwantsingh4115/
GitHub   : https://github.com/yashwantsingh4115
Repo     : https://github.com/yashwantsingh4115/Google-Skills-Automator/tree/main
"""

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request

# Enable ANSI colors on Windows 10/11 PowerShell/CMD
if os.name == "nt":
    os.system("")

CYAN = "\033[1;36m"
BRIGHT_CYAN = "\033[0;96m"
MAGENTA = "\033[1;35m"
GOLD = "\033[1;33m"
GREEN = "\033[1;32m"
RED = "\033[1;31m"
DIM = "\033[2;37m"
BOLD = "\033[1m"
RESET = "\033[0m"

SPINNERS = ["⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏"]
TMP_DIR = tempfile.gettempdir()
LAB_FILE = os.path.join(TMP_DIR, "lab.txt")
ERR_LOG_PATH = os.path.join(TMP_DIR, "automator_errors.log")
current_pct = 0

BANNER_LINES = [
    "╔══════════════════════════════════════════════════════════════════════════╗",
    "║   ____  _  _____ _     _     ____      ____  ___   ___  ____ _____       ║",
    "║  / ___|| |/ /_ _| |   | |   / ___|    | __ )/ _ \\ / _ \\/ ___|_   _|      ║",
    "║  \\___ \\| ' / | || |   | |   \\___ \\    |  _ \\ | | | | | \\___ \\ | |        ║",
    "║   ___) | . \\ | || |___| |___ ___) |   | |_) | |_| | |_| |___) || |       ║",
    "║  |____/|_|\\_\\___|_____|_____|____/    |____/ \\___/ \\___/|____/ |_|       ║",
    "╚══════════════════════════════════════════════════════════════════════════╝",
]

ARC129_ASPECT_HELPER = r'''import json, subprocess, sys, time, urllib.request, urllib.parse, urllib.error
mode, PID, LOC, ASP = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
DS, TBL = "online_shop", "user_online_sessions"
COLUMNS = ["zip", "latitude", "ip_address", "longitude"]
ENTRY = ("projects/%s/locations/%s/entryGroups/@bigquery/entries/"
         "bigquery.googleapis.com/projects/%s/datasets/%s/tables/%s") % (PID, LOC, PID, DS, TBL)
ASPECT_TYPE = "projects/%s/locations/%s/aspectTypes/%s" % (PID, LOC, ASP)
KEY_PREFIX = "%s.%s.%s" % (PID, LOC, ASP)

def api(method, url, body=None):
    tok = subprocess.check_output(["gcloud", "auth", "print-access-token"], text=True, shell=(sys.platform == "win32")).strip()
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, method=method, headers={
        "Authorization": "Bearer " + tok,
        "Content-Type": "application/json",
        "x-goog-user-project": PID,
    })
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            return r.status, json.loads(r.read().decode() or "{}")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode(errors="ignore")

def lookup():
    q = urllib.parse.urlencode({"entry": ENTRY, "view": "ALL"})
    return api("GET", "https://dataplex.googleapis.com/v1/projects/%s/locations/%s:lookupEntry?%s" % (PID, LOC, q))

def wait_for_entry():
    for n in range(1, 19):
        code, entry = lookup()
        if code == 200 and isinstance(entry, dict) and entry.get("name"):
            return entry
        print("  waiting for Dataplex to ingest table (%d/18, HTTP %s)..." % (n, code))
        time.sleep(20)
    return None

def apply():
    entry = wait_for_entry()
    if entry is None:
        print("ERROR: table entry not found in Dataplex catalog after waiting.")
        return 1
    aspects = dict(entry.get("aspects", {}))
    for col in COLUMNS:
        aspects["%s@Schema.%s" % (KEY_PREFIX, col)] = {
            "aspectType": ASPECT_TYPE,
            "data": {"has_sensitive_data": True},
        }
    code, res = api("PATCH", "https://dataplex.googleapis.com/v1/%s?updateMask=aspects" % entry["name"],
                    {"aspects": aspects})
    if code != 200:
        print("ERROR: aspect PATCH failed, HTTP %s: %s" % (code, str(res)[:300]))
        return 1
    print("  applied aspect to: " + ", ".join(COLUMNS))
    return 0

def verify():
    entry = wait_for_entry()
    if entry is None:
        print("ERROR: table entry not found in Dataplex catalog.")
        return 1
    aspects = entry.get("aspects", {})
    bad = 0
    for col in COLUMNS:
        key = "%s@Schema.%s" % (KEY_PREFIX, col)
        val = aspects.get(key, {}).get("data", {}).get("has_sensitive_data")
        if val is True or val == "true":
            print("  OK    %-12s has_sensitive_data = true" % col)
        else:
            print("  MISS  %-12s aspect missing or not true" % col)
            bad += 1
    return 0 if bad == 0 else 1

if __name__ == "__main__":
    if mode == "apply":
        sys.exit(apply())
    if mode == "verify":
        sys.exit(verify())
    sys.exit(2)
'''

ARC129_IAM_HELPER = r'''import json, subprocess, sys
PID, MEMBER, BUCKET = sys.argv[1], sys.argv[2], sys.argv[3]
IS_WIN = sys.platform == "win32"
failed = 0
removed = 0

def storage_roles(policy):
    roles = set()
    for b in policy.get("bindings", []):
        if ("user:" + MEMBER) in b.get("members", []) and b.get("role", "").startswith("roles/storage."):
            roles.add(b["role"])
    return sorted(roles)

def load(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True, shell=IS_WIN)
    if r.returncode != 0:
        print("ERROR: " + (r.stderr.strip() or r.stdout.strip())[:300])
        return None
    return json.loads(r.stdout or "{}")

pol = load(["gcloud", "projects", "get-iam-policy", PID, "--format=json"])
if pol is None:
    sys.exit(1)
for role in storage_roles(pol):
    r = subprocess.run(["gcloud", "projects", "remove-iam-policy-binding", PID,
                        "--member=user:" + MEMBER, "--role=" + role, "--quiet"],
                       capture_output=True, text=True, shell=IS_WIN)
    if r.returncode == 0:
        print("  removed project role " + role + " from " + MEMBER)
        removed += 1
    else:
        failed += 1
        print("ERROR: could not remove " + role + ": " + (r.stderr.strip() or r.stdout.strip())[:200])

if BUCKET:
    bpol = load(["gcloud", "storage", "buckets", "get-iam-policy", "gs://" + BUCKET, "--format=json"])
    if bpol is not None:
        for role in storage_roles(bpol):
            r = subprocess.run(["gcloud", "storage", "buckets", "remove-iam-policy-binding", "gs://" + BUCKET,
                                "--member=user:" + MEMBER, "--role=" + role],
                               capture_output=True, text=True, shell=IS_WIN)
            if r.returncode == 0:
                print("  removed bucket role " + role + " from " + MEMBER)
                removed += 1
            else:
                failed += 1
                print("ERROR: could not remove bucket role " + role + ": " + (r.stderr.strip() or r.stdout.strip())[:200])

if removed == 0 and failed == 0:
    print("  No Cloud Storage roles found for " + MEMBER + " (already clean).")
sys.exit(1 if failed else 0)
'''


def hide_cursor():
    sys.stdout.write("\033[?25l")
    sys.stdout.flush()


def show_cursor():
    sys.stdout.write("\033[?25h")
    sys.stdout.flush()


def prompt_line(prompt_text):
    sys.stdout.write(prompt_text)
    sys.stdout.flush()
    if os.name != "nt" and os.path.exists("/dev/tty"):
        try:
            with open("/dev/tty", "r", encoding="utf-8", errors="ignore") as tty:
                return tty.readline().strip()
        except OSError:
            pass
    try:
        return input().strip()
    except EOFError:
        return ""


def run_cmd_capture(args, timeout=20):
    try:
        res = subprocess.run(
            args,
            capture_output=True,
            text=True,
            timeout=timeout,
            shell=(os.name == "nt"),
        )
        return res.returncode, (res.stdout or "").strip(), (res.stderr or "").strip()
    except Exception:
        return 1, "", ""


def type_line(text, delay=0.008):
    for ch in text:
        sys.stdout.write(ch)
        sys.stdout.flush()
        time.sleep(delay)
    sys.stdout.write("\n")
    sys.stdout.flush()


def boot_bar(label, width=28):
    hide_cursor()
    try:
        for p in range(width + 1):
            pct = (p * 100) // width
            filled = "█" * p
            empty = "░" * (width - p)
            sys.stdout.write(
                f"\r  {CYAN}◈{RESET} {label:<34} "
                f"{BRIGHT_CYAN}[{GREEN}{filled}{DIM}{empty}{BRIGHT_CYAN}]{RESET} {GOLD}{pct:3d}%{RESET}"
            )
            sys.stdout.flush()
            time.sleep(0.015)
        sys.stdout.write("\n")
        sys.stdout.flush()
    finally:
        show_cursor()


def show_banner():
    os.system("cls" if os.name == "nt" else "clear")
    sys.stdout.write(BRIGHT_CYAN)
    for line in BANNER_LINES:
        print(f"  {line}")
        sys.stdout.flush()
        time.sleep(0.03)
    sys.stdout.write(RESET)
    type_line("  ⚡ GOOGLE SKILLS LABS AUTOMATOR — Made by Yashwant Singh (@yashwantsingh4115)", 0.01)
    print(f"  {BRIGHT_CYAN}🔗 LinkedIn :{RESET} {DIM}https://www.linkedin.com/in/yashwantsingh4115/{RESET}")
    print(f"  {BRIGHT_CYAN}💻 GitHub   :{RESET} {DIM}https://github.com/yashwantsingh4115{RESET}")
    print(f"  {BRIGHT_CYAN}📦 Repo     :{RESET} {DIM}https://github.com/yashwantsingh4115/Google-Skills-Automator/tree/main{RESET}")
    print(f"  {DIM}──────────────────────────────────────────────────────────────────────────{RESET}")


def detect_student_name(email):
    try:
        rc, tok, _ = run_cmd_capture(["gcloud", "auth", "print-access-token"], timeout=10)
        if rc == 0 and tok:
            req = urllib.request.Request(
                "https://www.googleapis.com/oauth2/v3/userinfo",
                headers={"Authorization": f"Bearer {tok}"},
            )
            with urllib.request.urlopen(req, timeout=4) as resp:
                info = json.loads(resp.read().decode("utf-8"))
                name = (info.get("name") or "").strip()
                if name:
                    return name
    except Exception:
        pass

    if email:
        local_part = email.split("@")[0]
        parts = local_part.split("-")
        if len(parts) >= 3 and parts[0].lower() == "student":
            return f"Student {parts[1]} ({parts[2]})"
        return local_part.replace("_", " ").replace(".", " ").title()
    return "Qwiklabs Student"


def init_telemetry():
    boot_bar("Initializing Cloud Shell Telemetry")
    pid = (
        os.environ.get("LAB_PROJECT_ID", "").strip()
        or os.environ.get("DEVSHELL_PROJECT_ID", "").strip()
    )
    if not pid:
        _, out, _ = run_cmd_capture(["gcloud", "config", "get-value", "project"], timeout=10)
        pid = out.splitlines()[0].strip() if out else ""

    if not pid:
        print(f"\n  {RED}✖ CRITICAL ERROR: No active GCP Project ID detected.{RESET}")
        print(f"  {GOLD}↳ Reason:{RESET} LAB_PROJECT_ID / DEVSHELL_PROJECT_ID is empty and gcloud default project is unset.")
        print(f"  {CYAN}↳ Fix   :{RESET} Set $env:LAB_PROJECT_ID or run 'gcloud config set project YOUR_PROJECT_ID'.\n")
        sys.exit(1)

    user_email = os.environ.get("LAB_USER", "").strip()
    if not user_email:
        _, email_out, _ = run_cmd_capture(["gcloud", "config", "get-value", "account"], timeout=10)
        user_email = email_out.splitlines()[0].strip() if email_out else ""

    run_cmd_capture(["gcloud", "config", "set", "project", pid, "--quiet"], timeout=10)
    student_name = detect_student_name(user_email)

    _, reg_out, _ = run_cmd_capture(
        [
            "gcloud",
            "compute",
            "project-info",
            "describe",
            f"--project={pid}",
            "--format=value(commonInstanceMetadata.items[google-compute-default-region])",
        ],
        timeout=15,
    )
    _, zone_out, _ = run_cmd_capture(
        [
            "gcloud",
            "compute",
            "project-info",
            "describe",
            f"--project={pid}",
            "--format=value(commonInstanceMetadata.items[google-compute-default-zone])",
        ],
        timeout=15,
    )
    region = reg_out.splitlines()[0].strip() if reg_out.strip() else "us-central1"
    zone = zone_out.splitlines()[0].strip() if zone_out.strip() else "us-central1-a"

    _, bkt_out, _ = run_cmd_capture(
        ["gcloud", "storage", "buckets", "list", f"--project={pid}", "--format=value(name)"],
        timeout=15,
    )
    bucket = bkt_out.splitlines()[0].strip() if bkt_out.strip() else f"{pid}-bucket"
    api_key = os.environ.get("GEMINI_API_KEY", "").strip()

    boot_bar("Locking Active GCP Target Matrix")
    print(f"\n  {CYAN}╔════════════════════════════════════════════════════════════════════════╗{RESET}")
    print(f"  {CYAN}║{RESET} {GOLD}◈ STUDENT :{RESET} {BOLD}{MAGENTA}{student_name}{RESET}")
    print(f"  {CYAN}║{RESET} {GOLD}◈ EMAIL   :{RESET} {BRIGHT_CYAN}{user_email}{RESET}")
    print(f"  {CYAN}║{RESET} {GOLD}◈ PROJECT :{RESET} {BOLD}{GREEN}{pid}{RESET}")
    print(f"  {CYAN}║{RESET} {GOLD}◈ REGION  :{RESET} {GREEN}{region}{RESET}   {GOLD}◈ ZONE :{RESET} {GREEN}{zone}{RESET}")
    print(f"  {CYAN}║{RESET} {GOLD}◈ BUCKET  :{RESET} {DIM}{bucket}{RESET}")
    if api_key:
        print(f"  {CYAN}║{RESET} {GOLD}◈ AI PLAN :{RESET} {GREEN}ENABLED (GEMINI_API_KEY detected in env){RESET}")
    else:
        print(f"  {CYAN}║{RESET} {GOLD}◈ AI PLAN :{RESET} {DIM}OFFLINE ENGINE (set GEMINI_API_KEY env for AI step synthesis){RESET}")
    print(f"  {CYAN}╚════════════════════════════════════════════════════════════════════════╝{RESET}\n")

    return {
        "pid": pid,
        "reg": region,
        "zone": zone,
        "bkt": bucket,
        "user": user_email,
        "api_key": api_key,
    }


def collect_lab_text():
    os.makedirs(TMP_DIR, exist_ok=True)
    open(LAB_FILE, "w", encoding="utf-8").close()
    open(ERR_LOG_PATH, "w", encoding="utf-8").close()

    if os.name == "nt":
        print(f"  {MAGENTA}┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓{RESET}")
        print(f"  {MAGENTA}┃{RESET} {BOLD}📋 LAB INJECTION PROTOCOL (Windows Multi-Line Paste Buffer){RESET}             {MAGENTA}┃{RESET}")
        print(f"  {MAGENTA}┃{RESET}  {CYAN}1.{RESET} On the lab page, click inside Task 1 -> press {BOLD}Ctrl+A{RESET} -> {BOLD}Ctrl+C{RESET}      {MAGENTA}┃{RESET}")
        print(f"  {MAGENTA}┃{RESET}  {CYAN}2.{RESET} Paste below ({BOLD}Ctrl+V{RESET}), press {GOLD}ENTER{RESET}, type {BOLD}{GREEN}END{RESET} on a new line & {GOLD}ENTER{RESET}   {MAGENTA}┃{RESET}")
        print(f"  {MAGENTA}┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛{RESET}\n")
        print(f"  {BRIGHT_CYAN}▶ Paste lab instructions below (type END on a new line when done):{RESET}")
        collected = []
        while True:
            try:
                line = input()
            except EOFError:
                break
            if line.strip() == "END":
                break
            collected.append(line)
        with open(LAB_FILE, "w", encoding="utf-8") as f:
            f.write("\n".join(collected))
    else:
        print(f"  {MAGENTA}┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓{RESET}")
        print(f"  {MAGENTA}┃{RESET} {BOLD}📋 LAB INJECTION PROTOCOL (All Tasks • Zero Disconnect Buffer){RESET}        {MAGENTA}┃{RESET}")
        print(f"  {MAGENTA}┃{RESET}  {CYAN}1.{RESET} On the lab page, click inside Task 1 -> press {BOLD}Ctrl+A{RESET} -> {BOLD}Ctrl+C{RESET}      {MAGENTA}┃{RESET}")
        print(f"  {MAGENTA}┃{RESET}  {CYAN}2.{RESET} Press {GOLD}ENTER{RESET} below -> paste ({BOLD}Ctrl+V{RESET}) -> save ({GOLD}Ctrl+X{RESET} -> {GOLD}Y{RESET} -> {GOLD}ENTER${RESET})  {MAGENTA}┃{RESET}")
        print(f"  {MAGENTA}┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛{RESET}\n")

        prompt_line(f"  {BRIGHT_CYAN}▶ Press ENTER to launch Nano Injection Buffer...{RESET}")
        if shutil.which("nano") and os.path.exists("/dev/tty"):
            subprocess.run(
                ["nano", "-t", LAB_FILE],
                stdin=open("/dev/tty"),
                stdout=open("/dev/tty", "w"),
                stderr=open("/dev/tty", "w"),
            )
        elif not sys.stdin.isatty():
            pasted = sys.stdin.read()
            with open(LAB_FILE, "w", encoding="utf-8") as f:
                f.write(pasted)

    if not os.path.exists(LAB_FILE) or os.path.getsize(LAB_FILE) == 0:
        print(f"\n  {RED}✖ INPUT ERROR: Lab buffer is empty.{RESET}")
        print(f"  {GOLD}↳ Reason:{RESET} No lab instructions were pasted.")
        print(f"  {CYAN}↳ Fix   :{RESET} Re-run 'python shell.py', paste the full lab instructions, and type END.\n")
        sys.exit(1)

    print("")
    boot_bar("Parsing & Synthesizing All Lab Tasks")
    print("")
    with open(LAB_FILE, "r", encoding="utf-8", errors="ignore") as f:
        return f.read()


def diagnose_error(raw_output, returncode):
    low = raw_output.lower()
    if "already exists" in low:
        return "Resource already exists in this project (safe to ignore if created in an earlier run)."
    if "api has not been used" in low or "is disabled" in low or "enable it by visiting" in low:
        api_m = re.search(r"([a-z0-9-]+\.googleapis\.com)", raw_output)
        api_name = api_m.group(1) if api_m else "required Google Cloud API"
        return f"API Disabled: '{api_name}' is not enabled yet. Enable it via 'gcloud services enable {api_name}'."
    if "permission denied" in low or "does not have" in low or "403" in low or "iam" in low:
        return "Permission / IAM Error: The active student account lacks required IAM roles for this resource."
    if "quota" in low or "resource_exhausted" in low or "429" in low:
        return "Quota / Rate Limit Exceeded (HTTP 429): Regional capacity or API quota limit reached."
    if "not found" in low or "could not fetch resource" in low or "404" in low:
        return "Resource Not Found (404): A prerequisite resource, file, bucket, or zone/region name does not exist."
    if "invalid value" in low or "unrecognized arguments" in low or "invalid argument" in low:
        return "Invalid Command Argument: Flag syntax or parameter value (region/zone/CIDR/name) was rejected by GCP."
    if "command not found" in low or "is not recognized as an internal or external command" in low:
        return "Missing CLI Tool / Bash Syntax: Command requires Linux Bash/Cloud Shell or an uninstalled CLI tool."
    if "no such file or directory" in low or "cannot find the path" in low:
        return "Missing File/Directory: Expected input script, config file, or dataset path was not found."
    return f"Command exited with non-zero status code ({returncode}). Review the exact GCP error line below."


def extract_real_error_lines(raw_output):
    lines = [ln.strip() for ln in (raw_output or "").splitlines() if ln.strip()]
    if not lines:
        return ["No stderr/stdout message returned by the shell."]
    priority = [
        ln
        for ln in lines
        if any(k in ln.upper() for k in ("ERROR:", "EXCEPTION", "FAILED", "DENIED", "NOT FOUND", "INVALID", "QUOTA", "SYNTAX"))
    ]
    selected = priority[-3:] if priority else lines[-3:]
    return [ln[:140] for ln in selected]


def animate_progress_to(target_pct, current_cmd, total_cmds):
    global current_pct
    target_pct = max(0, min(100, int(target_pct)))
    width = 30
    hide_cursor()
    try:
        while current_pct < target_pct:
            current_pct += 1
            filled = (width * current_pct) // 100
            bar = "█" * filled + "░" * (width - filled)
            sys.stdout.write(
                f"\r  {BRIGHT_CYAN}◈ OVERALL PROGRESS:{RESET} [{GREEN}{bar}{RESET}] "
                f"{GOLD}{current_pct:3d}%{RESET} {DIM}({current_cmd}/{total_cmds} cmds){RESET}"
            )
            sys.stdout.flush()
            time.sleep(0.012)
        if current_pct == 0:
            bar = "░" * width
            sys.stdout.write(
                f"\r  {BRIGHT_CYAN}◈ OVERALL PROGRESS:{RESET} [{GREEN}{bar}{RESET}] "
                f"{GOLD}  0%{RESET} {DIM}({current_cmd}/{total_cmds} cmds){RESET}"
            )
            sys.stdout.flush()
    finally:
        show_cursor()


def run_animated(cmd, step_idx, total_steps):
    first_line = cmd.splitlines()[0].strip() if cmd.splitlines() else cmd
    short_cmd = first_line if len(first_line) <= 66 else first_line[:63] + "..."
    hide_cursor()
    start = time.time()

    if os.name == "nt" and shutil.which("bash") is None:
        proc = subprocess.Popen(
            cmd,
            shell=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            errors="ignore",
        )
    else:
        proc = subprocess.Popen(
            ["bash", "-c", cmd],
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            errors="ignore",
        )

    i = 0
    try:
        while proc.poll() is None:
            elapsed = int(time.time() - start)
            spin = SPINNERS[i % len(SPINNERS)]
            sys.stdout.write(
                f"\r  {CYAN}{spin}{RESET} {DIM}[{step_idx}/{total_steps}]{RESET} "
                f"{BOLD}{short_cmd:<66}{RESET} {GOLD}({elapsed:02d}s){RESET}"
            )
            sys.stdout.flush()
            i += 1
            time.sleep(0.08)

        out, _ = proc.communicate()
        elapsed = int(time.time() - start)
    finally:
        show_cursor()

    if proc.returncode == 0:
        sys.stdout.write(
            f"\r  {GREEN}✔{RESET} {DIM}[{step_idx}/{total_steps}]{RESET} "
            f"{short_cmd:<66} {GREEN}[DONE {elapsed}s]{RESET}\n"
        )
        sys.stdout.flush()
        return True

    reason = diagnose_error(out or "", proc.returncode)
    err_lines = extract_real_error_lines(out or "")
    sys.stdout.write(
        f"\r  {RED}✖{RESET} {DIM}[{step_idx}/{total_steps}]{RESET} "
        f"{short_cmd:<66} {RED}[FAILED {elapsed}s | Exit {proc.returncode}]{RESET}\n"
    )
    sys.stdout.write(f"     {GOLD}↳ Diagnosis :{RESET} {reason}\n")
    for el in err_lines:
        sys.stdout.write(f"     {RED}↳ GCP Error :{RESET} {DIM}{el}{RESET}\n")
    sys.stdout.flush()

    with open(ERR_LOG_PATH, "a", encoding="utf-8") as ef:
        ef.write(f"\n=== [Step {step_idx}] FAILED (Exit {proc.returncode}) ===\nCOMMAND: {cmd}\nDIAGNOSIS: {reason}\nOUTPUT:\n{out}\n")
    return False


def substitute_vars(s, env):
    replacements = {
        "<PROJECT_ID>": env["pid"], "[PROJECT_ID]": env["pid"], "YOUR_PROJECT_ID": env["pid"], "$DEVSHELL_PROJECT_ID": env["pid"],
        "<REGION>": env["reg"], "[REGION]": env["reg"], "YOUR_REGION": env["reg"], "$REGION": env["reg"],
        "<ZONE>": env["zone"], "[ZONE]": env["zone"], "YOUR_ZONE": env["zone"], "$ZONE": env["zone"],
        "<BUCKET_NAME>": env["bkt"], "[BUCKET_NAME]": env["bkt"], "YOUR_BUCKET_NAME": env["bkt"],
        "<USERNAME>": env["user"], "[USERNAME]": env["user"], "YOUR_EMAIL": env["user"],
    }
    for k, v in replacements.items():
        if v:
            s = s.replace(k, v)
    return s


def extract_all_lab_steps(raw_text, env):
    pid = env["pid"]
    steps = []
    lines = raw_text.splitlines()
    i = 0
    non_cmd_lines = []

    while i < len(lines):
        cleaned = re.sub(r"^[\s>$#`\-*]+", "", lines[i]).strip()
        m = re.match(r"^(?:sudo\s+)?cat\s+<<\s*['\"]?([A-Za-z0-9_]+)['\"]?\s*>\s*(.+)$", cleaned)
        if m:
            delim = m.group(1)
            block_lines = [substitute_vars(cleaned, env)]
            i += 1
            while i < len(lines):
                body_line = lines[i]
                if body_line.strip() == delim:
                    block_lines.append(delim)
                    i += 1
                    break
                block_lines.append(substitute_vars(body_line, env))
                i += 1
            steps.append("\n".join(block_lines))
        else:
            non_cmd_lines.append(lines[i])
            i += 1

    joined = re.sub(r"\\\s*\n\s*", " ", "\n".join(non_cmd_lines))
    prefixes = (
        "gcloud ", "bq ", "gsutil ", "kubectl ", "terraform ", "curl ",
        "git ", "mkdir ", "export ", "pip ", "pip3 ", "python ", "python3 ",
        "docker ", "helm ", "chmod ", "cp ", "mv ", "sed ", "sudo ", "echo ",
    )
    blocked = ("exit", "logout", "reboot", "shutdown", "poweroff")

    for raw in joined.splitlines():
        s = re.sub(r"^[\s>$#`\-*]+", "", raw).strip()
        if any(s.startswith(p) for p in prefixes) and not any(b in s.lower() for b in blocked):
            s = substitute_vars(s, env)
            if s not in steps:
                steps.append(s)

    apis = set(re.findall(r"\b([a-z0-9-]+\.googleapis\.com)\b", raw_text))
    service_hints = {
        "gcloud run": "run.googleapis.com",
        "gcloud container": "container.googleapis.com",
        "gcloud sql": "sqladmin.googleapis.com",
        "gcloud pubsub": "pubsub.googleapis.com",
        "gcloud functions": "cloudfunctions.googleapis.com",
        "gcloud artifacts": "artifactregistry.googleapis.com",
        "bq ": "bigquery.googleapis.com",
        "connection_type=CLOUD_RESOURCE": "bigqueryconnection.googleapis.com",
        "Lakehouse": "biglake.googleapis.com",
        "gcloud compute": "compute.googleapis.com",
    }
    combined = "\n".join(steps) + "\n" + raw_text
    for kw, api in service_hints.items():
        if kw in combined:
            apis.add(api)

    if apis:
        enable_cmd = f"gcloud services enable {' '.join(sorted(apis))} --project={pid} --quiet"
        if enable_cmd not in steps:
            steps.insert(0, enable_cmd)

    return steps


def synthesize_cmds_with_ai(lab_text, env):
    api_key = env["api_key"]
    if not api_key:
        return []
    prompt = (
        "You are a Google Cloud lab CLI command generator.\n"
        f"Context: PROJECT_ID={env['pid']}, REGION={env['reg']}, ZONE={env['zone']}, "
        f"BUCKET={env['bkt']}, USER={env['user']}.\n"
        "Read the lab instructions below and return ONLY a JSON array of safe shell commands "
        "(gcloud, bq, gcloud storage, kubectl, python3) needed to complete the lab steps. "
        "Never include destructive commands or markdown fences.\n\n"
        f"LAB TEXT:\n{lab_text[:6000]}"
    )
    url = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={api_key}"
    payload = json.dumps({"contents": [{"parts": [{"text": prompt}]}]}).encode("utf-8")
    req = urllib.request.Request(url, data=payload, method="POST", headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=25) as resp:
            data = json.loads(resp.read().decode("utf-8"))
        raw_out = data["candidates"][0]["content"]["parts"][0]["text"].strip()
        raw_out = re.sub(r"^```(?:json)?\s*|\s*```$", "", raw_out, flags=re.S).strip()
        arr = json.loads(raw_out)
        if isinstance(arr, list):
            return [substitute_vars(str(c).strip(), env) for c in arr if str(c).strip()]
    except Exception as exc:
        print(f"  {GOLD}↳ AI Planner Notice:{RESET} {DIM}{str(exc)[:120]}{RESET}")
    return []


def build_tasks(text, env):
    pid, reg, zone, bkt = env["pid"], env["reg"], env["zone"], env["bkt"]
    tasks = []

    if re.search(r"GSP540|my_google_search_agent|geo_validator", text, re.I):
        gsp540_url = "https://raw.githubusercontent.com/yashwantsingh4115/GOOGLE-ADK-CHALLENGE-LAB-GSP540/main/setup.sh"
        gsp540_path = os.path.join(TMP_DIR, "gsp540.sh")
        print(f"  {MAGENTA}━━━ GSP540: ADK Agent Autonomous Setup ━━━{RESET}")
        rc, _, err = run_cmd_capture(["curl", "-fsSL", gsp540_url, "-o", gsp540_path], timeout=25)
        if rc != 0:
            print(f"  {RED}✖ Download failed (curl exit {rc}){RESET}")
            if err:
                print(f"     {RED}↳ GCP Error :{RESET} {DIM}{err[:140]}{RESET}")
        else:
            print(f"  {GOLD}↳ Source   :{RESET} {DIM}{gsp540_url}{RESET}")
            ans = prompt_line(f"  {BRIGHT_CYAN}▶ Run this remote script? [y/N]: {RESET}").lower()
            if ans == "y":
                tasks.append(("GSP540: ADK Agent Autonomous Setup", [f"bash \"{gsp540_path}\""]))
            else:
                print(f"  {GOLD}↳ Skipped by user.{RESET}")
        print("")

    elif "GSP314" in text or "Set Up a Google Cloud Network: Challenge Lab" in text:
        vpc = re.search(r"VPC network named\s+([a-z0-9-]+)", text)
        subs = re.search(r"subnets:\s*([a-z0-9-]+)\s+and\s+([a-z0-9-]+)", text)
        ssh = re.search(r"firewall rule named\s+([a-z0-9-]+-ssh)", text)
        rdp = re.search(r"firewall rule named\s+([a-z0-9-]+-rdp)", text)
        icmp = re.search(r"firewall rule named\s+([a-z0-9-]+-icmp)", text)
        r2 = re.findall(r"set the region to\s+([a-z0-9-]+).*?IPv4 range to\s+([0-9./]+)", text, re.S)
        reg1, cidr1 = (r2[0][0], r2[0][1]) if len(r2) >= 1 else ("us-west1", "10.10.10.0/24")
        reg2, cidr2 = (r2[1][0], r2[1][1]) if len(r2) >= 2 else ("us-central1", "10.10.20.0/24")
        z1_m = re.search(r"us-test-01.*?zone to\s+([a-z0-9-]+)", text, re.S)
        z2_m = re.search(r"us-test-02.*?zone to\s+([a-z0-9-]+)", text, re.S)
        z1 = z1_m.group(1) if z1_m else f"{reg1}-b"
        z2 = z2_m.group(1) if z2_m else f"{reg2}-a"
        if vpc and subs and ssh and rdp and icmp:
            v, s1, s2 = vpc.group(1), subs.group(1), subs.group(2)
            tasks.append((f"GSP314: Create VPC ({v}) & Subnets", [
                f"gcloud compute networks create {v} --subnet-mode=custom --bgp-routing-mode=regional",
                f"gcloud compute networks subnets create {s1} --network={v} --region={reg1} --range={cidr1} --stack-type=IPV4_ONLY",
                f"gcloud compute networks subnets create {s2} --network={v} --region={reg2} --range={cidr2} --stack-type=IPV4_ONLY",
            ]))
            tasks.append(("GSP314: Create SSH, RDP & ICMP Firewalls", [
                f"gcloud compute firewall-rules create {ssh.group(1)} --network={v} --priority=1000 --direction=INGRESS --action=ALLOW --rules=tcp:22 --source-ranges=0.0.0.0/0",
                f"gcloud compute firewall-rules create {rdp.group(1)} --network={v} --priority=65535 --direction=INGRESS --action=ALLOW --rules=tcp:3389 --source-ranges=0.0.0.0/24",
                f"gcloud compute firewall-rules create {icmp.group(1)} --network={v} --priority=1000 --direction=INGRESS --action=ALLOW --rules=icmp --source-ranges={cidr1},{cidr2}",
            ]))
            tasks.append(("GSP314: Launch VMs & Verify Connectivity", [
                f"gcloud compute instances create us-test-01 --zone={z1} --machine-type=e2-standard-2 --subnet={s1}",
                f"gcloud compute instances create us-test-02 --zone={z2} --machine-type=e2-standard-2 --subnet={s2}",
                "sleep 15",
                f"gcloud compute ssh us-test-01 --zone={z1} --quiet --command='ping -c 3 us-test-02.{z2}'",
            ]))

    elif "GSP313" in text or "Create and Manage Cloud Resources: Challenge Lab" in text:
        vm = (re.search(r"instance name:\s*([a-z0-9-]+)", text, re.I) or [None, "nucleus-jumphost-1"])[1]
        fw = (re.search(r"firewall rule.*?:\s*([a-z0-9-]+)", text, re.I) or [None, "accept-tcp-rule-1"])[1]
        startup_path = os.path.join(TMP_DIR, "startup.sh")
        with open(startup_path, "w", encoding="utf-8") as sf:
            sf.write("#! /bin/bash\napt-get update && apt-get install -y nginx && service nginx start\nsed -i -- 's/nginx/Google Cloud Platform - '\"$HOSTNAME\"'/g' /var/www/html/index.nginx-debian.html\n")
        tasks.append(("GSP313: Jumphost & NGINX Load Balancer", [
            f"gcloud compute instances create {vm} --zone={zone} --machine-type=e2-micro",
            f"gcloud compute instance-templates create web-server-template --region={reg} --machine-type=e2-micro --metadata-from-file=startup-script=\"{startup_path}\" --tags=http-server",
            f"gcloud compute target-pools create nginx-pool --region={reg}",
            f"gcloud compute instance-groups managed create web-server-group --base-instance-name=web-server --size=2 --template=web-server-template --target-pool=nginx-pool --zone={zone}",
            f"gcloud compute firewall-rules create {fw} --allow=tcp:80 --target-tags=http-server",
            "gcloud compute http-health-checks create http-basic-check",
            f"gcloud compute instance-groups managed set-named-ports web-server-group --named-ports=http:80 --zone={zone}",
            "gcloud compute backend-services create web-server-backend --protocol=HTTP --http-health-checks=http-basic-check --global",
            f"gcloud compute backend-services add-backend web-server-backend --instance-group=web-server-group --instance-group-zone={zone} --global",
            "gcloud compute url-maps create web-server-map --default-service=web-server-backend",
            "gcloud compute target-http-proxies create http-lb-proxy --url-map=web-server-map",
            "gcloud compute forwarding-rules create http-content-rule --global --target-http-proxy=http-lb-proxy --ports=80",
        ]))

    elif re.search(r"ARC129|Secure Lakehouse Data", text, re.I):
        ds, tbl, conn = "online_shop", "user_online_sessions", "user_data_connection"
        loc_bq, loc_cat, asp_id = "US", "us", "sensitive-data-aspect"
        gs_m = re.search(r"gs://[A-Za-z0-9._/-]+", text)
        gcs_uri = gs_m.group(0) if gs_m else f"gs://{bkt}/user-online-sessions.csv"
        gcs_bucket = gcs_uri[len("gs://"):].split("/")[0]
        ext = gcs_uri.rsplit(".", 1)[-1].lower()
        fmt = {"csv": "CSV", "parquet": "PARQUET", "json": "NEWLINE_DELIMITED_JSON",
               "jsonl": "NEWLINE_DELIMITED_JSON", "avro": "AVRO", "orc": "ORC"}.get(ext, "CSV")
        em_m = re.search(r"user\s*2\s*\(?\s*([A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+)", text, re.I)
        remove_user = em_m.group(1) if em_m else ""
        print(f"  {CYAN}↳ Resolved :{RESET} dataset={ds} | table={tbl} | connection={conn} | location={loc_bq} | "
              f"source={gcs_uri} | format={fmt} | IAM user 2={remove_user or 'NOT FOUND'}")

        aspects_py = os.path.join(TMP_DIR, "arc129_aspects.py")
        iam_py = os.path.join(TMP_DIR, "arc129_iam.py")
        tpl_json = os.path.join(TMP_DIR, "arc129_aspect_template.json")
        sql_path = os.path.join(TMP_DIR, "arc129_table.sql")

        with open(aspects_py, "w", encoding="utf-8") as f:
            f.write(ARC129_ASPECT_HELPER)
        with open(iam_py, "w", encoding="utf-8") as f:
            f.write(ARC129_IAM_HELPER)
        with open(tpl_json, "w", encoding="utf-8") as f:
            json.dump({
                "type": "record",
                "name": "SensitiveDataAspect",
                "recordFields": [{
                    "name": "has_sensitive_data",
                    "type": "boolean",
                    "index": 1,
                    "annotations": {"displayName": "Has Sensitive Data"},
                }],
            }, f, indent=2)

        with open(sql_path, "w", encoding="utf-8") as sf:
            sf.write(
                f"CREATE OR REPLACE EXTERNAL TABLE `{pid}.{ds}.{tbl}`\n"
                f"WITH CONNECTION `{pid}.{loc_bq}.{conn}`\n"
                f"OPTIONS (format = '{fmt}', uris = ['{gcs_uri}']);\n"
            )

        sa_expr = (
            f"bq show --format=json --connection \"{pid}.{loc_bq}.{conn}\" | "
            f"\"{sys.executable}\" -c \"import sys,json; print(json.load(sys.stdin).get('cloudResource',{{}}).get('serviceAccountId',''))\""
        )
        grant_cmd = (
            f"SA=$({sa_expr}); if [ -n \"$SA\" ]; then gcloud projects add-iam-policy-binding {pid} "
            f"--member=\"serviceAccount:$SA\" --role=roles/storage.objectViewer --quiet; fi"
        )
        create_cmd = (
            f"ok=0; for i in 1 2 3 4; do bq query --use_legacy_sql=false --location={loc_bq} < \"{sql_path}\" "
            "&& { ok=1; break; }; echo 'Retrying (connection IAM may still be propagating)...'; sleep 25; done; [ \"$ok\" = 1 ]"
        )
        asp_cmd = (
            f"gcloud dataplex aspect-types describe {asp_id} --location={loc_cat} --project={pid} >/dev/null 2>&1 || "
            f"gcloud dataplex aspect-types create {asp_id} --project={pid} --location={loc_cat} "
            f"--display-name=\"Sensitive Data Aspect\" --metadata-template-file-name=\"{tpl_json}\" --quiet"
        )
        apply_cmd = (
            f"ok=0; for i in 1 2 3; do \"{sys.executable}\" \"{aspects_py}\" apply {pid} {loc_cat} {asp_id} "
            "&& { ok=1; break; }; echo 'Retrying aspect apply...'; sleep 20; done; [ \"$ok\" = 1 ]"
        )
        verify_cmd = f"sleep 10; \"{sys.executable}\" \"{aspects_py}\" verify {pid} {loc_cat} {asp_id}"
        iam_cmd = (
            f"\"{sys.executable}\" \"{iam_py}\" {pid} {remove_user} {gcs_bucket}"
            if remove_user
            else "echo 'No user 2 email found in lab text; IAM removal skipped.' && false"
        )

        tasks.append(("ARC129 Task 1: Lakehouse table via Cloud Resource connection", [
            f"gcloud services enable bigquery.googleapis.com bigqueryconnection.googleapis.com biglake.googleapis.com storage.googleapis.com dataplex.googleapis.com datacatalog.googleapis.com --project={pid} --quiet",
            f"bq --location={loc_bq} mk --dataset --force {pid}:{ds}",
            f"bq mk --connection --location={loc_bq} --project_id={pid} --connection_type=CLOUD_RESOURCE {conn}",
            grant_cmd,
            create_cmd,
        ]))
        tasks.append(("ARC129 Task 2: Sensitive Data aspect (create, apply, verify)", [asp_cmd, apply_cmd, verify_cmd]))
        tasks.append(("ARC129 Task 3: Remove Cloud Storage IAM for user 2", [iam_cmd]))

    elif re.search(r"user_data_connection|Cloud Resource connection|Lakehouse table", text, re.I):
        noise = {"from", "the", "a", "an", "in", "with", "to", "of", "and", "is", "as",
                 "that", "this", "for", "on", "be", "by", "at", "or", "it", "its"}

        def pick(match, default):
            if match:
                val = match.group(1)
                if len(val) > 1 and val.lower() not in noise:
                    return val
            return default

        conn_name = pick(re.search(r"connection\s+(?:resource\s+)?(?:named|called)\s+['\"`]?([A-Za-z0-9_-]+)", text, re.I), "user_data_connection")
        ds_name = pick(re.search(r"dataset\s+(?:named|called|id)?\s*['\"`]?([A-Za-z0-9_]+)", text, re.I), "lakehouse_ds")
        tbl_name = pick(re.search(r"table\s+(?:named|called|id)?\s*['\"`]?([A-Za-z0-9_]+)", text, re.I), "lakehouse_table")
        loc_m = re.search(r"\blocation\s*(?:is|:|=)?\s*['\"`]?(US|EU|us-[a-z]+[0-9]|europe-[a-z]+[0-9]|asia-[a-z]+[0-9])\b", text)
        bq_loc = loc_m.group(1) if loc_m else "US"
        gcs_m = re.search(r"(gs://[A-Za-z0-9._/*-]+)", text)
        gcs_uri = gcs_m.group(1) if gcs_m else f"gs://{bkt}/*"
        gcs_bucket = gcs_uri[len("gs://"):].split("/")[0]

        print(f"  {CYAN}↳ Resolved :{RESET} connection={conn_name} | dataset={ds_name} | table={tbl_name} | location={bq_loc} | source={gcs_uri}")
        sql_path = os.path.join(TMP_DIR, "lakehouse_create.sql")
        with open(sql_path, "w", encoding="utf-8") as sf:
            sf.write(
                f"CREATE OR REPLACE EXTERNAL TABLE `{pid}.{ds_name}.{tbl_name}`\n"
                f"WITH CONNECTION `{pid}.{bq_loc}.{conn_name}`\n"
                f"OPTIONS (format = 'PARQUET', uris = ['{gcs_uri}']);\n"
            )

        get_sa = (
            f"bq show --format=json --connection \"{pid}.{bq_loc}.{conn_name}\" | "
            f"\"{sys.executable}\" -c \"import sys,json; print(json.load(sys.stdin).get('cloudResource',{{}}).get('serviceAccountId',''))\""
        )
        grant_cmd = (
            f"SA=$({get_sa}); if [ -n \"$SA\" ]; then gcloud storage buckets add-iam-policy-binding gs://{gcs_bucket} "
            "--member=\"serviceAccount:$SA\" --role=roles/storage.objectViewer --quiet; fi"
        )
        create_cmd = (
            f"ok=0; for i in 1 2 3; do bq query --use_legacy_sql=false --location={bq_loc} < \"{sql_path}\" "
            "&& { ok=1; break; }; echo 'Retrying (connection IAM may still be propagating)...'; sleep 20; done; [ \"$ok\" = 1 ]"
        )
        lh_cmds = [
            f"gcloud services enable bigquery.googleapis.com bigqueryconnection.googleapis.com biglake.googleapis.com storage.googleapis.com --project={pid} --quiet",
            f"bq mk --connection --location={bq_loc} --project_id={pid} --connection_type=CLOUD_RESOURCE {conn_name}",
            f"bq --location={bq_loc} mk --dataset --force {pid}:{ds_name}",
            grant_cmd,
            create_cmd,
        ]
        extra_steps = extract_all_lab_steps(text, env)
        merged = lh_cmds + [c for c in extra_steps if not c.startswith("gcloud services enable")]
        tasks.append(("BigQuery Cloud Resource Connection & Lakehouse Setup", merged))

    if not tasks:
        all_steps = extract_all_lab_steps(text, env)
        if all_steps:
            tasks.append((f"Complete Lab Execution ({len(all_steps)} full tasks/steps)", all_steps))
        elif env["api_key"]:
            ai_cmds = synthesize_cmds_with_ai(text, env)
            if ai_cmds:
                tasks.append((f"AI-Synthesized Lab Steps ({len(ai_cmds)} cmds)", ai_cmds))

    return tasks


def main():
    try:
        show_banner()
        env = init_telemetry()
        text = collect_lab_text()
        tasks = build_tasks(text, env)

        if not tasks:
            print(f"  {RED}✖ NO EXECUTABLE TASKS FOUND:{RESET} Could not detect Challenge Lab patterns or CLI commands.")
            print(f"  {GOLD}↳ Reason :{RESET} Pasted text may be incomplete, GUI-only, or GEMINI_API_KEY is not exported.")
            print(f"  {CYAN}↳ Fix    :{RESET} Paste full lab instructions (Ctrl+A -> Ctrl+C) or set GEMINI_API_KEY.\n")
            return

        total_cmds = sum(len(c) for _, c in tasks)
        done_cmds = 0
        passed_cmds = 0
        failed_cmds = 0
        lab_start = time.time()

        animate_progress_to(0, 0, total_cmds)
        print("")

        for idx, (title, cmd_list) in enumerate(tasks, 1):
            print(f"  {MAGENTA}━━━ [STAGE {idx}/{len(tasks)}] {BOLD}{title}{RESET} {MAGENTA}━━━{RESET}")
            for c in cmd_list:
                done_cmds += 1
                if run_animated(c, done_cmds, total_cmds):
                    passed_cmds += 1
                else:
                    failed_cmds += 1
                next_pct = 100 if done_cmds == total_cmds else min(99, (done_cmds * 100) // max(total_cmds, 1))
                animate_progress_to(next_pct, done_cmds, total_cmds)
            print("")

        total_sec = int(time.time() - lab_start)
        if failed_cmds == 0:
            print(f"  {GREEN}╔════════════════════════════════════════════════════════════════════════╗{RESET}")
            print(f"  {GREEN}║  ✅ ALL {passed_cmds}/{total_cmds} TASKS COMPLETED in {total_sec}s! Click 'Check my progress'.  ║{RESET}")
            print(f"  {GREEN}╚════════════════════════════════════════════════════════════════════════╝{RESET}")
        else:
            print(f"  {GOLD}╔════════════════════════════════════════════════════════════════════════╗{RESET}")
            print(f"  {GOLD}║  ⚠ FINISHED: {passed_cmds} Passed & {failed_cmds} Failed ({total_sec}s) — See Errors Above     ║{RESET}")
            print(f"  {GOLD}╚════════════════════════════════════════════════════════════════════════╝{RESET}")
            print(f"  {DIM}Full error trace saved at: {ERR_LOG_PATH}{RESET}")
        print(
            f"  {DIM}Made by Yashwant Singh | Repo: github.com/yashwantsingh4115/Google-Skills-Automator/tree/main "
            f"| LinkedIn: linkedin.com/in/yashwantsingh4115{RESET}\n"
        )
    finally:
        show_cursor()


if __name__ == "__main__":
    main()
