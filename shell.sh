#!/usr/bin/env bash
# ==============================================================================
#  GOOGLE SKILLS LABS AUTOMATOR — FULL ANIMATED CYBER-EDITION
#  Zero API Key • Zero Login • Live Student Name & Email Detection
#  Engineered by: Yashwant Singh (@yashwantsingh4115)
#  LinkedIn : https://www.linkedin.com/in/yashwantsingh4115/
#  GitHub   : https://github.com/yashwantsingh4115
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
type_line "  ⚡ GOOGLE SKILLS LABS AUTOMATOR — Engineered by Yashwant Singh (@yashwantsingh4115)" 0.01
echo -e "  ${BRIGHT_CYAN}🔗 LinkedIn :${RESET} ${DIM}https://www.linkedin.com/in/yashwantsingh4115/${RESET}"
echo -e "  ${BRIGHT_CYAN}💻 GitHub   :${RESET} ${DIM}https://github.com/yashwantsingh4115${RESET}"
echo -e "  ${DIM}──────────────────────────────────────────────────────────────────────────${RESET}"

boot_bar "Initializing Cloud Shell Telemetry"

export PROJECT_ID="${DEVSHELL_PROJECT_ID:-$(gcloud config get-value project 2>/dev/null)}"
export USER_EMAIL="$(gcloud config get-value account 2>/dev/null)"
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
echo -e "  ${MAGENTA}┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓${RESET}"
echo -e "  ${MAGENTA}┃${RESET} ${BOLD}📋 LAB INJECTION PROTOCOL (Zero Disconnect Unlimited Buffer)${RESET}             ${MAGENTA}┃${RESET}"
echo -e "  ${MAGENTA}┃${RESET}  ${CYAN}1.${RESET} Lab page par Task 1 par click karein → ${BOLD}Ctrl+A${RESET} → ${BOLD}Ctrl+C${RESET}              ${MAGENTA}┃${RESET}"
echo -e "  ${MAGENTA}┃${RESET}  ${CYAN}2.${RESET} Niche ${GOLD}ENTER${RESET} dabayein → Editor mein ${BOLD}Ctrl+V${RESET} → ${GOLD}Ctrl+X${RESET} → ${GOLD}Y${RESET} → ${GOLD}ENTER${RESET}    ${MAGENTA}┃${RESET}"
echo -e "  ${MAGENTA}┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛${RESET}\n"

read -rp "$(echo -e "  ${BRIGHT_CYAN}▶ Press ENTER to launch Nano Injection Buffer...${RESET}")" _ < /dev/tty
nano -t /tmp/lab.txt < /dev/tty > /dev/tty

if [ ! -s /tmp/lab.txt ]; then
  echo -e "\n  ${RED}✖ Buffer empty. Aborting sequence.${RESET}"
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

SPINNERS = ["⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏"]

def draw_progress(current, total, stage_label):
    width = 30
    filled = int(width * current / max(total, 1))
    bar = "█" * filled + "░" * (width - filled)
    pct = int(100 * current / max(total, 1))
    sys.stdout.write(f"\r  {BRIGHT_CYAN}◈ OVERALL PROGRESS:{RESET} [{GREEN}{bar}{RESET}] {GOLD}{pct:3d}%{RESET} {DIM}({current}/{total} cmds){RESET}\n")
    sys.stdout.flush()

def run_animated(cmd, step_idx, total_steps):
    short_cmd = cmd if len(cmd) <= 68 else cmd[:65] + "..."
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
        sys.stdout.write(f"\r  {CYAN}{spin}{RESET} {DIM}[{step_idx}/{total_steps}]{RESET} {BOLD}{short_cmd:<68}{RESET} {GOLD}({elapsed:02d}s){RESET}")
        sys.stdout.flush()
        i += 1
        time.sleep(0.08)

    out, _ = proc.communicate()
    elapsed = int(time.time() - start)
    sys.stdout.write("\033[?25h")

    if proc.returncode == 0:
        sys.stdout.write(f"\r  {GREEN}✔{RESET} {DIM}[{step_idx}/{total_steps}]{RESET} {short_cmd:<68} {GREEN}[DONE {elapsed}s]{RESET}\n")
    else:
        err_lines = (out or "").strip().splitlines()
        last_err = err_lines[-1][:95] if err_lines else "Check console"
        sys.stdout.write(f"\r  {GOLD}⚠{RESET} {DIM}[{step_idx}/{total_steps}]{RESET} {short_cmd:<68} {GOLD}[WARN {elapsed}s]{RESET}\n")
        sys.stdout.write(f"     {DIM}↳ {last_err}{RESET}\n")
    sys.stdout.flush()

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

# --- MODULE 4: UNIVERSAL GUIDED-LAB & NLP EXTRACTOR ---
if not tasks:
    joined = re.sub(r"\\\s*\n\s*", " ", text)
    prefixes = ("gcloud ", "bq ", "gsutil ", "kubectl ", "terraform ", "curl ", "git ", "mkdir ", "export ", "pip ", "pip3 ", "python ", "python3 ", "docker ", "helm ", "chmod ", "cp ", "mv ", "sed ", "cat ")
    cmds = []
    for raw in joined.splitlines():
        s = raw.strip()
        if any(s.startswith(p) for p in prefixes) and not any(b in s.lower() for b in ("exit", "logout", "reboot", "shutdown")):
            for k, v in {
                "<PROJECT_ID>": pid, "[PROJECT_ID]": pid, "YOUR_PROJECT_ID": pid, "$DEVSHELL_PROJECT_ID": pid,
                "<REGION>": reg, "[REGION]": reg, "YOUR_REGION": reg,
                "<ZONE>": zone, "[ZONE]": zone, "YOUR_ZONE": zone,
                "<BUCKET_NAME>": bkt, "[BUCKET_NAME]": bkt, "YOUR_BUCKET_NAME": bkt,
                "<USERNAME>": user, "[USERNAME]": user
            }.items():
                s = s.replace(k, v)
            if s not in cmds:
                cmds.append(s)
    if cmds:
        tasks.append((f"Auto-Extracted Lab Commands ({len(cmds)} steps)", cmds))

if not tasks:
    print(f"  {GOLD}⚠ No CLI commands matched. Paste this Challenge Lab's text in chat to add its module!{RESET}")
else:
    total_cmds = sum(len(c) for _, c in tasks)
    done_cmds = 0
    lab_start = time.time()

    for idx, (title, cmd_list) in enumerate(tasks, 1):
        print(f"  {MAGENTA}━━━ [STAGE {idx}/{len(tasks)}] {BOLD}{title}{RESET} {MAGENTA}━━━{RESET}")
        for c in cmd_list:
            done_cmds += 1
            run_animated(c, done_cmds, total_cmds)
        draw_progress(done_cmds, total_cmds, title)
        print("")

    total_sec = int(time.time() - lab_start)
    print(f"  {GREEN}╔════════════════════════════════════════════════════════════════════════╗{RESET}")
    print(f"  {GREEN}║  ✅ LAB COMPLETED in {total_sec}s! Go to Google Skills -> 'Check my progress'  ║{RESET}")
    print(f"  {GREEN}╚════════════════════════════════════════════════════════════════════════╝{RESET}")
    print(f"  {DIM}Built by Yashwant Singh | LinkedIn: linkedin.com/in/yashwantsingh4115 | GitHub: github.com/yashwantsingh4115{RESET}\n")
PYEOF
