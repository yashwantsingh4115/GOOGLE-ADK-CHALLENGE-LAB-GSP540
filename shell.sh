#!/usr/bin/env bash
# ==============================================================================
#  GOOGLE SKILLS LABS AUTOMATOR — FULL ANIMATED CYBER-EDITION
#  Zero API Key • Zero Login • Live Student Detection • Real Error Diagnostics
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

# Auto-detect Student Name (from OAuth profile or formatted Qwiklabs student ID)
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
echo -e "  ${MAGENTA}┃${RESET} ${BOLD}📋 LAB INJECTION PROTOCOL (Zero Disconnect Unlimited Buffer)${RESET}             ${MAGENTA}┃${RESET}"
echo -e "  ${MAGENTA}┃${RESET}  ${CYAN}1.${RESET} Lab page par Task 1 par click karein → ${BOLD}Ctrl+A${RESET} → ${BOLD}Ctrl+C${RESET}              ${MAGENTA}┃${RESET}"
echo -e "  ${MAGENTA}┃${RESET}  ${CYAN}2.${RESET} Niche ${GOLD}ENTER${RESET} dabayein → Editor mein ${BOLD}Ctrl+V${RESET} → ${GOLD}Ctrl+X${RESET} → ${GOLD}Y${RESET} → ${GOLD}ENTER${RESET}    ${MAGENTA}┃${RESET}"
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
boot_bar "Parsing & Synthesizing Lab Blueprint"
echo ""

# ==============================================================================
# 3. ANIMATED PYTHON PARSER & LIVE EXECUTION ENGINE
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
    short_cmd = cmd if len(cmd) <= 66 else cmd[:63] + "..."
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

def substitute_vars(cmd):
    replacements = {
        "<PROJECT_ID>": pid, "[PROJECT_ID]": pid, "YOUR_PROJECT_ID": pid, "$DEVSHELL_PROJECT_ID": pid,
        "<REGION>": reg, "[REGION]": reg, "YOUR_REGION": reg, "$REGION": reg,
        "<ZONE>": zone, "[ZONE]": zone, "YOUR_ZONE": zone, "$ZONE": zone,
        "<BUCKET_NAME>": bkt, "[BUCKET_NAME]": bkt, "YOUR_BUCKET_NAME": bkt,
        "<USERNAME>": user, "[USERNAME]": user, "YOUR_EMAIL": user
    }
    for k, v in replacements.items():
        if v:
            cmd = cmd.replace(k, v)
    return cmd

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

# --- MODULE 4: UNIVERSAL CLI EXTRACTOR & RESOURCE FALLBACK ---
if not tasks:
    joined = re.sub(r"\\\s*\n\s*", " ", text)
    prefixes = (
        "gcloud ", "bq ", "gsutil ", "kubectl ", "terraform ", "curl ",
        "git ", "mkdir ", "export ", "pip ", "pip3 ", "python ", "python3 ",
        "docker ", "helm ", "chmod ", "cp ", "mv ", "sed ", "cat ", "sudo ", "echo "
    )
    blocked = ("exit", "logout", "reboot", "shutdown", "poweroff")
    cmds = []
    for raw in joined.splitlines():
        s = re.sub(r"^[\s>$#`\-*]+", "", raw).strip()
        if any(s.startswith(p) for p in prefixes) and not any(b in s.lower() for b in blocked):
            s = substitute_vars(s)
            if s not in cmds:
                cmds.append(s)

    if cmds:
        tasks.append((f"Auto-Extracted Lab Commands ({len(cmds)} steps)", cmds))
    else:
        fallback_cmds = []
        bkts = re.findall(r"(?:create|make)\s+(?:a\s+)?(?:Cloud Storage\s+)?bucket\s+(?:named|called)?\s*`?([a-z0-9][a-z0-9._-]{2,62})`?", text, re.I)
        for b in dict.fromkeys(bkts):
            fallback_cmds.append(f"gcloud storage buckets create gs://{b} --location={reg}")

        datasets = re.findall(r"(?:create|make)\s+(?:a\s+)?(?:BigQuery\s+)?dataset\s+(?:named|called)?\s*`?([a-zA-Z0-9_]+)`?", text, re.I)
        for d in dict.fromkeys(datasets):
            fallback_cmds.append(f"bq --location={reg} mk --dataset --force {pid}:{d}")

        topics = re.findall(r"(?:create|publish to)\s+(?:a\s+)?(?:Pub/Sub\s+)?topic\s+(?:named|called)?\s*`?([a-zA-Z0-9._-]+)`?", text, re.I)
        if topics:
            fallback_cmds.append("gcloud services enable pubsub.googleapis.com --quiet")
            for t in dict.fromkeys(topics):
                fallback_cmds.append(f"gcloud pubsub topics create {t}")

        if fallback_cmds:
            tasks.append((f"Synthesized Resource Commands ({len(fallback_cmds)} steps)", fallback_cmds))

if not tasks:
    print(f"  {GOLD}⚠ No CLI commands matched. Paste this Challenge Lab's text in chat to add its module!{RESET}")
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
        print(f"  {GREEN}║  ✅ ALL {passed_cmds}/{total_cmds} COMMANDS SUCCEEDED in {total_sec}s! Click 'Check my progress'.  ║{RESET}")
        print(f"  {GREEN}╚════════════════════════════════════════════════════════════════════════╝{RESET}")
    else:
        print(f"  {GOLD}╔════════════════════════════════════════════════════════════════════════╗{RESET}")
        print(f"  {GOLD}║  ⚠ FINISHED with {passed_cmds} Passed & {failed_cmds} Failed ({total_sec}s) — See Errors Above   ║{RESET}")
        print(f"  {GOLD}╚════════════════════════════════════════════════════════════════════════╝{RESET}")
        print(f"  {DIM}Full error trace saved at: {err_log_path}{RESET}")
    print(f"  {DIM}Made by Yashwant Singh | Repo: github.com/yashwantsingh4115/Google-Skills-Automator/tree/main | LinkedIn: linkedin.com/in/yashwantsingh4115{RESET}\n")
PYEOF
