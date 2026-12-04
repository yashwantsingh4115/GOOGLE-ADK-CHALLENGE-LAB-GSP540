#!/usr/bin/env bash
# ==============================================================================
#  GOOGLE SKILLS LABS AUTOMATOR — FULL ANIMATED CYBER-EDITION
#  Zero API Key • Zero Login • Auto API Enable • Heredoc + CLI + BigLake Runner
#  Made by: Yashwant Singh (@yashwantsingh4115)
#  LinkedIn : https://www.linkedin.com/in/yashwantsingh4115/
#  GitHub   : https://github.com/yashwantsingh4115
#  Repo     : https://github.com/yashwantsingh4115/Google-Skills-Automator/tree/main
# ==============================================================================

CYAN='\033[1;36m'
BRIGHT_CYAN='\033[0;96m'
MAGENTA='\033[1;35m'
GOLD='\033[1;33m'
GREEN='\033[1;32m'
RED='\033[1;31m'
DIM='\033[2;37m'
BOLD='\033[1m'
RESET='\033[0m'

set +e
trap 'tput cnorm 2>/dev/null || true' EXIT INT TERM

type_line() {
  local text="$1"
  local delay="${2:-0.008}"
  for ((i=0; i<${#text}; i++)); do
    printf "%s" "${text:$i:1}"
    sleep "$delay"
  done
  printf "\n"
}

boot_bar() {
  local label="$1"
  local width=28
  tput civis 2>/dev/null || true
  for ((p=0; p<=width; p++)); do
    local pct=$(( p * 100 / width ))
    local filled=$(printf "%${p}s" | tr ' ' '█')
    local empty=$(printf "%$((width - p))s" | tr ' ' '░')
    printf "\r  ${CYAN}◈${RESET} %-34s ${BRIGHT_CYAN}[${GREEN}%s${DIM}%s${BRIGHT_CYAN}]${RESET} ${GOLD}%3d%%${RESET}" "$label" "$filled" "$empty" "$pct"
    sleep 0.015
  done
  printf "\n"
  tput cnorm 2>/dev/null || true
}

# ==============================================================================
# 1. ANIMATED CYBER BOOT, BRANDING & AUTHOR LINKS
# ==============================================================================
clear
echo -e "${BRIGHT_CYAN}"
while IFS= read -r line; do
  echo -e "  $line"
  sleep 0.03
done << 'BANNER'
╔══════════════════════════════════════════════════════════════════════════╗
║   ____  _  _____ _     _     ____      ____  ___   ___  ____ _____       ║
║  / ___|| |/ /_ _| |   | |   / ___|    | __ )/ _ \ / _ \/ ___|_   _|      ║
║  \___ \| ' / | || |   | |   \___ \    |  _ \ | | | | | \___ \ | |        ║
║   ___) | . \ | || |___| |___ ___) |   | |_) | |_| | |_| |___) || |       ║
║  |____/|_|\_\___|_____|_____|____/    |____/ \___/ \___/|____/ |_|       ║
╚══════════════════════════════════════════════════════════════════════════╝
BANNER
echo -e "${RESET}"
type_line "  ⚡ GOOGLE SKILLS LABS AUTOMATOR — Made by Yashwant Singh (@yashwantsingh4115)" 0.01
echo -e "  ${BRIGHT_CYAN}🔗 LinkedIn :${RESET} ${DIM}https://www.linkedin.com/in/yashwantsingh4115/${RESET}"
echo -e "  ${BRIGHT_CYAN}💻 GitHub   :${RESET} ${DIM}https://github.com/yashwantsingh4115${RESET}"
echo -e "  ${BRIGHT_CYAN}📦 Repo     :${RESET} ${DIM}https://github.com/yashwantsingh4115/Google-Skills-Automator/tree/main${RESET}"
echo -e "  ${DIM}──────────────────────────────────────────────────────────────────────────${RESET}"

boot_bar "Initializing Cloud Shell Telemetry"

export PROJECT_ID="${DEVSHELL_PROJECT_ID:-$(gcloud config get-value project 2>/dev/null)}"
export USER_EMAIL="$(gcloud config get-value account 2>/dev/null)"

if [ -z "$PROJECT_ID" ]; then
  echo -e "\n  ${RED}✖ CRITICAL ERROR: No active GCP Project ID detected in Cloud Shell.${RESET}"
  echo -e "  ${GOLD}↳ Reason:${RESET} DEVSHELL_PROJECT_ID is empty and gcloud default project is unset."
  echo -e "  ${CYAN}↳ Fix   :${RESET} Run 'gcloud config set project YOUR_PROJECT_ID' and re-run this script.\n"
  exit 1
fi

gcloud config set project "$PROJECT_ID" --quiet 2>/dev/null

RAW_NAME=$(python3 - << 'NAMEEOF' 2>/dev/null
import os, json, subprocess, urllib.request

email = os.environ.get("USER_EMAIL", "")
display_name = ""

try:
    tok = subprocess.check_output(["gcloud", "auth", "print-access-token"], stderr=subprocess.DEVNULL, text=True).strip()
    if tok:
        req = urllib.request.Request("https://www.googleapis.com/oauth2/v3/userinfo", headers={"Authorization": f"Bearer {tok}"})
        info = json.loads(urllib.request.urlopen(req, timeout=4).read().decode())
        display_name = info.get("name", "").strip()
except Exception:
    pass

if not display_name and email:
    local_part = email.split("@")[0]
    parts = local_part.split("-")
    if len(parts) >= 3 and parts[0].lower() == "student":
        display_name = f"Student {parts[1]} ({parts[2]})"
    else:
        display_name = local_part.replace("_", " ").replace(".", " ").title()

print(display_name or "Qwiklabs Student")
NAMEEOF
)
export STUDENT_NAME="${RAW_NAME:-Qwiklabs Student}"

export REGION=$(gcloud compute project-info describe --project="$PROJECT_ID" --format="value(commonInstanceMetadata.items[google-compute-default-region])" 2>/dev/null)
export ZONE=$(gcloud compute project-info describe --project="$PROJECT_ID" --format="value(commonInstanceMetadata.items[google-compute-default-zone])" 2>/dev/null)
export REGION="${REGION:-us-central1}"
export ZONE="${ZONE:-us-central1-a}"
export BUCKET=$(gcloud storage buckets list --project="$PROJECT_ID" --format="value(name)" 2>/dev/null | head -n 1)
export BUCKET="${BUCKET:-${PROJECT_ID}-bucket}"

boot_bar "Locking Active GCP Target Matrix"

echo -e "\n  ${CYAN}╔════════════════════════════════════════════════════════════════════════╗${RESET}"
echo -e "  ${CYAN}║${RESET} ${GOLD}◈ STUDENT :${RESET} ${BOLD}${MAGENTA}$STUDENT_NAME${RESET}"
echo -e "  ${CYAN}║${RESET} ${GOLD}◈ EMAIL   :${RESET} ${BRIGHT_CYAN}$USER_EMAIL${RESET}"
echo -e "  ${CYAN}║${RESET} ${GOLD}◈ PROJECT :${RESET} ${BOLD}${GREEN}$PROJECT_ID${RESET}"
echo -e "  ${CYAN}║${RESET} ${GOLD}◈ REGION  :${RESET} ${GREEN}$REGION${RESET}   ${GOLD}◈ ZONE :${RESET} ${GREEN}$ZONE${RESET}"
echo -e "  ${CYAN}║${RESET} ${GOLD}◈ BUCKET  :${RESET} ${DIM}$BUCKET${RESET}"
echo -e "  ${CYAN}╚════════════════════════════════════════════════════════════════════════╝${RESET}\n"

# ==============================================================================
# 2. UNLIMITED PASTE BUFFER EDITOR
# ==============================================================================
> /tmp/lab.txt
> /tmp/automator_errors.log
echo -e "  ${MAGENTA}┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓${RESET}"
echo -e "  ${MAGENTA}┃${RESET} ${BOLD}📋 LAB INJECTION PROTOCOL (All Tasks • Zero Disconnect Buffer)${RESET}        ${MAGENTA}┃${RESET}"
echo -e "  ${MAGENTA}┃${RESET}  ${CYAN}1.${RESET} On the lab page, click inside Task 1 -> press ${BOLD}Ctrl+A${RESET} -> ${BOLD}Ctrl+C${RESET}      ${MAGENTA}┃${RESET}"
echo -e "  ${MAGENTA}┃${RESET}  ${CYAN}2.${RESET} Press ${GOLD}ENTER${RESET} below -> paste (${BOLD}Ctrl+V${RESET}) -> save (${GOLD}Ctrl+X${RESET} -> ${GOLD}Y${RESET} -> ${GOLD}ENTER${RESET})  ${MAGENTA}┃${RESET}"
echo -e "  ${MAGENTA}┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛${RESET}\n"

read -rp "$(echo -e "  ${BRIGHT_CYAN}▶ Press ENTER to launch Nano Injection Buffer...${RESET}")" _ < /dev/tty
nano -t /tmp/lab.txt < /dev/tty > /dev/tty

if [ ! -s /tmp/lab.txt ]; then
  echo -e "\n  ${RED}✖ INPUT ERROR: Lab buffer is empty.${RESET}"
  echo -e "  ${GOLD}↳ Reason:${RESET} Nothing was pasted or saved inside the Nano editor."
  echo -e "  ${CYAN}↳ Fix   :${RESET} Re-run the script, paste the full lab instructions, and press Ctrl+X -> Y -> Enter.\n"
  exit 1
fi

echo ""
boot_bar "Parsing & Synthesizing All Lab Tasks"
echo ""

# ==============================================================================
# 3. FULL-TASK PARSER, AUTO-API ENABLER & LIVE EXECUTION ENGINE
# ==============================================================================
python3 - << 'PYEOF'
import os, re, sys, time, subprocess

CYAN = "\033[1;36m"
BRIGHT_CYAN = "\033[0;96m"
GOLD = "\033[1;33m"
GREEN = "\033[1;32m"
MAGENTA = "\033[1;35m"
RED = "\033[1;31m"
DIM = "\033[2;37m"
BOLD = "\033[1m"
RESET = "\033[0m"

pid = os.environ["PROJECT_ID"]
reg = os.environ["REGION"]
zone = os.environ["ZONE"]
bkt = os.environ["BUCKET"]
user = os.environ["USER_EMAIL"]
text = open("/tmp/lab.txt", encoding="utf-8", errors="ignore").read()
err_log_path = "/tmp/automator_errors.log"

SPINNERS = ["⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏"]
current_pct = 0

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
    if "command not found" in low:
        return "Missing CLI Tool: A required binary or package is not installed in this Cloud Shell environment."
    if "no such file or directory" in low:
        return "Missing File/Directory: Expected input script, config file, or dataset path was not found."
    return f"Command exited with non-zero status code ({returncode}). Review the exact GCP error line below."

def extract_real_error_lines(raw_output):
    lines = [ln.strip() for ln in (raw_output or "").splitlines() if ln.strip()]
    if not lines:
        return ["No stderr/stdout message returned by the shell."]
    priority = [ln for ln in lines if any(k in ln.upper() for k in ("ERROR:", "EXCEPTION", "FAILED", "DENIED", "NOT FOUND", "INVALID", "QUOTA", "SYNTAX"))]
    selected = priority[-3:] if priority else lines[-3:]
    return [ln[:140] for ln in selected]

def animate_progress_to(target_pct, current_cmd, total_cmds):
    global current_pct
    target_pct = max(0, min(100, int(target_pct)))
    width = 30
    sys.stdout.write("\033[?25l")
    while current_pct < target_pct:
        current_pct += 1
        filled = int(width * current_pct / 100)
        bar = "█" * filled + "░" * (width - filled)
        sys.stdout.write(
            f"\r  {BRIGHT_CYAN}◈ OVERALL PROGRESS:{RESET} [{GREEN}{bar}{RESET}] {GOLD}{current_pct:3d}%{RESET} {DIM}({current_cmd}/{total_cmds} cmds){RESET}"
        )
        sys.stdout.flush()
        time.sleep(0.012)
    if current_pct == 0:
        bar = "░" * width
        sys.stdout.write(
            f"\r  {BRIGHT_CYAN}◈ OVERALL PROGRESS:{RESET} [{GREEN}{bar}{RESET}] {GOLD}  0%{RESET} {DIM}({current_cmd}/{total_cmds} cmds){RESET}"
        )
        sys.stdout.flush()
    sys.stdout.write("\033[?25h")

def run_animated(cmd, step_idx, total_steps):
    first_line = cmd.splitlines()[0].strip() if cmd.splitlines() else cmd
    short_cmd = first_line if len(first_line) <= 66 else first_line[:63] + "..."
    sys.stdout.write("\033[?25l")
    sys.stdout.flush()

    start = time.time()
    proc = subprocess.Popen(
        ["bash", "-c", cmd],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        errors="ignore"
    )

    i = 0
    while proc.poll() is None:
        elapsed = int(time.time() - start)
        spin = SPINNERS[i % len(SPINNERS)]
        sys.stdout.write(f"\r  {CYAN}{spin}{RESET} {DIM}[{step_idx}/{total_steps}]{RESET} {BOLD}{short_cmd:<66}{RESET} {GOLD}({elapsed:02d}s){RESET}")
        sys.stdout.flush()
        i += 1
        time.sleep(0.08)

    out, _ = proc.communicate()
    elapsed = int(time.time() - start)
    sys.stdout.write("\033[?25h")

    if proc.returncode == 0:
        sys.stdout.write(f"\r  {GREEN}✔{RESET} {DIM}[{step_idx}/{total_steps}]{RESET} {short_cmd:<66} {GREEN}[DONE {elapsed}s]{RESET}\n")
        sys.stdout.flush()
        return True
    else:
        reason = diagnose_error(out or "", proc.returncode)
        err_lines = extract_real_error_lines(out or "")
        sys.stdout.write(f"\r  {RED}✖{RESET} {DIM}[{step_idx}/{total_steps}]{RESET} {short_cmd:<66} {RED}[FAILED {elapsed}s | Exit {proc.returncode}]{RESET}\n")
        sys.stdout.write(f"     {GOLD}↳ Diagnosis :{RESET} {reason}\n")
        for el in err_lines:
            sys.stdout.write(f"     {RED}↳ GCP Error :{RESET} {DIM}{el}{RESET}\n")
        sys.stdout.flush()

        with open(err_log_path, "a", encoding="utf-8") as ef:
            ef.write(f"\n=== [Step {step_idx}] FAILED (Exit {proc.returncode}) ===\nCOMMAND: {cmd}\nDIAGNOSIS: {reason}\nOUTPUT:\n{out}\n")
        return False

def substitute_vars(s):
    replacements = {
        "<PROJECT_ID>": pid, "[PROJECT_ID]": pid, "YOUR_PROJECT_ID": pid, "$DEVSHELL_PROJECT_ID": pid,
        "<REGION>": reg, "[REGION]": reg, "YOUR_REGION": reg, "$REGION": reg,
        "<ZONE>": zone, "[ZONE]": zone, "YOUR_ZONE": zone, "$ZONE": zone,
        "<BUCKET_NAME>": bkt, "[BUCKET_NAME]": bkt, "YOUR_BUCKET_NAME": bkt,
        "<USERNAME>": user, "[USERNAME]": user, "YOUR_EMAIL": user
    }
    for k, v in replacements.items():
        if v:
            s = s.replace(k, v)
    return s

def extract_all_lab_steps(raw_text):
    steps = []
    lines = raw_text.splitlines()
    i = 0
    non_cmd_lines = []

    while i < len(lines):
        cleaned = re.sub(r"^[\s>$#`\-*]+", "", lines[i]).strip()
        m = re.match(r"^(?:sudo\s+)?cat\s+<<\s*['\"]?([A-Za-z0-9_]+)['\"]?\s*>\s*(.+)$", cleaned)
        if m:
            delim = m.group(1)
            header_cmd = substitute_vars(cleaned)
            block_lines = [header_cmd]
            i += 1
            while i < len(lines):
                body_line = lines[i]
                if body_line.strip() == delim:
                    block_lines.append(delim)
                    i += 1
                    break
                block_lines.append(substitute_vars(body_line))
                i += 1
            steps.append("\n".join(block_lines))
        else:
            non_cmd_lines.append(lines[i])
            i += 1

    joined = re.sub(r"\\\s*\n\s*", " ", "\n".join(non_cmd_lines))
    prefixes = (
        "gcloud ", "bq ", "gsutil ", "kubectl ", "terraform ", "curl ",
        "git ", "mkdir ", "export ", "pip ", "pip3 ", "python ", "python3 ",
        "docker ", "helm ", "chmod ", "cp ", "mv ", "sed ", "sudo ", "echo "
    )
    blocked = ("exit", "logout", "reboot", "shutdown", "poweroff")

    for raw in joined.splitlines():
        s = re.sub(r"^[\s>$#`\-*]+", "", raw).strip()
        if any(s.startswith(p) for p in prefixes) and not any(b in s.lower() for b in blocked):
            s = substitute_vars(s)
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
    combined_cmds_str = "\n".join(steps) + "\n" + raw_text
    for kw, api in service_hints.items():
        if kw in combined_cmds_str:
            apis.add(api)

    if apis:
        enable_cmd = f"gcloud services enable {' '.join(sorted(apis))} --project='{pid}' --quiet"
        if enable_cmd not in steps:
            steps.insert(0, enable_cmd)

    return steps

tasks = []

# --- MODULE 1: GSP540 (ADK Challenge Lab) ---
if re.search(r"GSP540|my_google_search_agent|geo_validator", text, re.I):
    tasks.append(("GSP540: ADK Agent Autonomous Setup", [
        "curl -sL https://raw.githubusercontent.com/yashwantsingh4115/GOOGLE-ADK-CHALLENGE-LAB-GSP540/main/setup.sh -o /tmp/gsp540.sh && bash /tmp/gsp540.sh"
    ]))

# --- MODULE 2: GSP314 (VPC Network Challenge Lab) ---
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
            f"gcloud compute networks subnets create {s2} --network={v} --region={reg2} --range={cidr2} --stack-type=IPV4_ONLY"
        ]))
        tasks.append(("GSP314: Create SSH, RDP & ICMP Firewalls", [
            f"gcloud compute firewall-rules create {ssh.group(1)} --network={v} --priority=1000 --direction=INGRESS --action=ALLOW --rules=tcp:22 --source-ranges=0.0.0.0/0",
            f"gcloud compute firewall-rules create {rdp.group(1)} --network={v} --priority=65535 --direction=INGRESS --action=ALLOW --rules=tcp:3389 --source-ranges=0.0.0.0/24",
            f"gcloud compute firewall-rules create {icmp.group(1)} --network={v} --priority=1000 --direction=INGRESS --action=ALLOW --rules=icmp --source-ranges={cidr1},{cidr2}"
        ]))
        tasks.append(("GSP314: Launch VMs & Verify Connectivity", [
            f"gcloud compute instances create us-test-01 --zone={z1} --machine-type=e2-standard-2 --subnet={s1}",
            f"gcloud compute instances create us-test-02 --zone={z2} --machine-type=e2-standard-2 --subnet={s2}",
            "sleep 15",
            f"gcloud compute ssh us-test-01 --zone={z1} --quiet --command='ping -c 3 us-test-02.{z2}'"
        ]))

# --- MODULE 3: GSP313 (Cloud Resources Challenge Lab) ---
elif "GSP313" in text or "Create and Manage Cloud Resources: Challenge Lab" in text:
    vm = (re.search(r"instance name:\s*([a-z0-9-]+)", text, re.I) or [None, "nucleus-jumphost-1"])[1]
    fw = (re.search(r"firewall rule.*?:\s*([a-z0-9-]+)", text, re.I) or [None, "accept-tcp-rule-1"])[1]
    tasks.append(("GSP313: Jumphost & NGINX Load Balancer", [
        f"gcloud compute instances create {vm} --zone={zone} --machine-type=e2-micro",
        "cat << 'STARTUP' > /tmp/startup.sh\n#! /bin/bash\napt-get update && apt-get install -y nginx && service nginx start\nsed -i -- 's/nginx/Google Cloud Platform - '\"$HOSTNAME\"'/g' /var/www/html/index.nginx-debian.html\nSTARTUP",
        f"gcloud compute instance-templates create web-server-template --region={reg} --machine-type=e2-micro --metadata-from-file=startup-script=/tmp/startup.sh --tags=http-server",
        f"gcloud compute target-pools create nginx-pool --region={reg}",
        f"gcloud compute instance-groups managed create web-server-group --base-instance-name=web-server --size=2 --template=web-server-template --target-pool=nginx-pool --zone={zone}",
        f"gcloud compute firewall-rules create {fw} --allow=tcp:80 --target-tags=http-server",
        "gcloud compute http-health-checks create http-basic-check",
        f"gcloud compute instance-groups managed set-named-ports web-server-group --named-ports=http:80 --zone={zone}",
        "gcloud compute backend-services create web-server-backend --protocol=HTTP --http-health-checks=http-basic-check --global",
        f"gcloud compute backend-services add-backend web-server-backend --instance-group=web-server-group --instance-group-zone={zone} --global",
        "gcloud compute url-maps create web-server-map --default-service=web-server-backend",
        "gcloud compute target-http-proxies create http-lb-proxy --url-map=web-server-map",
        "gcloud compute forwarding-rules create http-content-rule --global --target-http-proxy=http-lb-proxy --ports=80"
    ]))

# --- MODULE 4: BIGQUERY CLOUD RESOURCE CONNECTION & LAKEHOUSE TABLE ---
elif re.search(r"user_data_connection|Cloud Resource connection|Lakehouse table", text, re.I):
    conn_m = re.search(r"connection resource named\s+['\"]?([a-zA-Z0-9_-]+)['\"]?", text, re.I)
    conn_name = conn_m.group(1) if conn_m else "user_data_connection"

    loc_m = re.search(r"\b(us|eu|asia|us-central1|us-east1|us-east4|us-west1|europe-west1|asia-south1)\b", text)
    bq_loc = loc_m.group(1) if loc_m else ("US" if reg.startswith("us-") else ("EU" if reg.startswith("eu-") else "US"))

    ds_m = re.search(r"(?:dataset|schema)\s+(?:named|called|id)?\s*['\"]?([a-zA-Z0-9_]+)['\"]?", text, re.I)
    tbl_m = re.search(r"(?:Lakehouse|external)?\s*table\s+(?:named|called|id)?\s*['\"]?([a-zA-Z0-9_]+)['\"]?", text, re.I)
    gcs_m = re.search(r"(gs://[a-zA-Z0-9._/-]+)", text)

    ds_name = ds_m.group(1) if ds_m else "lakehouse_ds"
    tbl_name = tbl_m.group(1) if tbl_m else "lakehouse_table"
    gcs_uri = gcs_m.group(1) if gcs_m else f"gs://{bkt}/*"

    lh_cmds = [
        f"gcloud services enable bigquery.googleapis.com bigqueryconnection.googleapis.com biglake.googleapis.com --project='{pid}' --quiet",
        f"bq mk --connection --location='{bq_loc}' --project_id='{pid}' --connection_type=CLOUD_RESOURCE {conn_name} || true",
        f"bq --location='{bq_loc}' mk --dataset --force {pid}:{ds_name} || true",
        (
            f"SA=$(bq show --format=json --connection '{pid}.{bq_loc}.{conn_name}' 2>/dev/null | python3 -c \"import sys,json; print(json.load(sys.stdin).get('cloudResource',{{}}).get('serviceAccountId',''))\"); "
            f"[ -n \"$SA\" ] && gcloud projects add-iam-policy-binding '{pid}' --member=\"serviceAccount:${{SA}}\" --role='roles/storage.objectViewer' --quiet >/dev/null 2>&1 || true"
        ),
        (
            f"bq query --use_legacy_sql=false --location='{bq_loc}' "
            f"\"CREATE OR REPLACE EXTERNAL TABLE `{pid}.{ds_name}.{tbl_name}` "
            f"WITH CONNECTION `{pid}.{bq_loc}.{conn_name}` "
            f"OPTIONS (format = 'PARQUET', uris = ['{gcs_uri}']);\""
        )
    ]
    extra_steps = extract_all_lab_steps(text)
    merged = lh_cmds + [c for c in extra_steps if not c.startswith("gcloud services enable")]
    tasks.append(("BigQuery Cloud Resource Connection & Lakehouse Setup", merged))

# --- MODULE 5: FULL ALL-TASKS UNIVERSAL EXTRACTOR ---
if not tasks:
    all_steps = extract_all_lab_steps(text)
    if all_steps:
        tasks.append((f"Complete Lab Execution ({len(all_steps)} full tasks/steps)", all_steps))

if not tasks:
    print(f"  {RED}✖ NO EXECUTABLE TASKS FOUND:{RESET} Could not detect Challenge Lab patterns or CLI commands.")
    print(f"  {GOLD}↳ Reason :{RESET} Pasted text may be incomplete or belong to a pure GUI/console-only lab.")
    print(f"  {CYAN}↳ Fix    :{RESET} Copy all tasks from the lab page (Ctrl+A -> Ctrl+C) and paste into the buffer.\n")
else:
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
            ok = run_animated(c, done_cmds, total_cmds)
            if ok:
                passed_cmds += 1
            else:
                failed_cmds += 1
            next_pct = 100 if done_cmds == total_cmds else min(99, int((done_cmds * 100) / max(total_cmds, 1)))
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
        print(f"  {DIM}Full error trace saved at: {err_log_path}{RESET}")
    print(f"  {DIM}Made by Yashwant Singh | Repo: github.com/yashwantsingh4115/Google-Skills-Automator/tree/main | LinkedIn: linkedin.com/in/yashwantsingh4115{RESET}\n")
PYEOF
