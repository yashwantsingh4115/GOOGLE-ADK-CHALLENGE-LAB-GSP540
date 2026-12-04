#!/usr/bin/env bash
# ==============================================================================
#  GOOGLE SKILLS (skills.google) — 100% OFFLINE UNLIMITED-PASTE LAB ENGINE
#  Zero Terminal Close | Unlimited Text Paste | Zero API Keys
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

# Prevent accidental shell termination
set +e
set -o ignoreeof 2>/dev/null || true
trap '' SIGQUIT 2>/dev/null || true

run_step() {
  local msg="$1"
  shift
  "$@" > /tmp/lab_step.log 2>&1 &
  local pid=$!
  local spin=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
  local i=0
  local start_ts=$(date +%s)
  tput civis 2>/dev/null || true
  while kill -0 "$pid" 2>/dev/null; do
    local elapsed=$(( $(date +%s) - start_ts ))
    printf "\r  ${CYAN}${spin[$i]}${RESET} ${BOLD}%-55s${RESET} ${DIM}(%02ds)${RESET}" "${msg}..." "$elapsed"
    i=$(( (i + 1) % 10 ))
    sleep 0.08
  done
  wait "$pid"
  local status=$?
  local total_time=$(( $(date +%s) - start_ts ))
  tput cnorm 2>/dev/null || true
  if [ $status -eq 0 ]; then
    printf "\r  ${GREEN}✔${RESET} ${BOLD}%-55s${RESET} ${GREEN}[DONE in %ds]${RESET}\n" "$msg" "$total_time"
  else
    printf "\r  ${GOLD}⚠${RESET} ${BOLD}%-55s${RESET} ${GOLD}[Check /tmp/lab_step.log]${RESET}\n" "$msg"
  fi
  return 0
}

clear
echo -e "${CYAN}"
cat << 'BANNER'
 ╔══════════════════════════════════════════════════════════════════════════╗
 ║   ____  _  _____ _     _     ____      ____  ___   ___  ____ _____       ║
 ║  / ___|| |/ /_ _| |   | |   / ___|    | __ )/ _ \ / _ \/ ___|_   _|      ║
 ║  \___ \| ' / | || |   | |   \___ \    |  _ \ | | | | | \___ \ | |        ║
 ║   ___) | . \ | || |___| |___ ___) |   | |_) | |_| | |_| |___) || |       ║
 ║  |____/|_|\_\___|_____|_____|____/    |____/ \___/ \___/|____/ |_|       ║
 ╚══════════════════════════════════════════════════════════════════════════╝
BANNER
echo -e "${RESET}"
echo -e "  ${BRIGHT_CYAN}⚡ Unlimited-Paste Google Skills Engine — Yashwant Singh (@yashwantsingh4115)${RESET}"
echo -e "  ${DIM}──────────────────────────────────────────────────────────────────────────${RESET}\n"

# ==============================================================================
# 1. CREDENTIALS & PROJECT INPUT
# ==============================================================================
DEFAULT_PROJECT="${DEVSHELL_PROJECT_ID:-$(gcloud config get-value project 2>/dev/null)}"
DEFAULT_USER="$(gcloud config get-value account 2>/dev/null)"

read -rp "$(echo -e "  ${GOLD}1. Username [${DEFAULT_USER:-student@qwiklabs.net}]: ${RESET}")" INPUT_USER
export STUDENT_USERNAME="${INPUT_USER:-$DEFAULT_USER}"

read -rsp "$(echo -e "  ${GOLD}2. Password: ${RESET}")" INPUT_PASS
export STUDENT_PASSWORD="$INPUT_PASS"
echo ""

read -rp "$(echo -e "  ${GOLD}3. Project ID [${DEFAULT_PROJECT}]: ${RESET}")" INPUT_PROJ
export PROJECT_ID="${INPUT_PROJ:-$DEFAULT_PROJECT}"

if [ -z "$PROJECT_ID" ]; then
  echo -e "\n${RED}✖ Project ID cannot be empty.${RESET}"
  return 1 2>/dev/null || true
fi

# ==============================================================================
# 2. LIVE GCP ENVIRONMENT AUTO-DETECTION
# ==============================================================================
echo -e "\n${CYAN}🔍 Scanning live GCP environment for ${GOLD}${PROJECT_ID}${CYAN}...${RESET}"
gcloud config set project "$PROJECT_ID" --quiet 2>/dev/null || true

export REGION=$(gcloud compute project-info describe --project="$PROJECT_ID" --format="value(commonInstanceMetadata.items[google-compute-default-region])" 2>/dev/null)
export ZONE=$(gcloud compute project-info describe --project="$PROJECT_ID" --format="value(commonInstanceMetadata.items[google-compute-default-zone])" 2>/dev/null)
export REGION="${REGION:-us-central1}"
export ZONE="${ZONE:-us-central1-a}"
export BUCKET_NAME=$(gcloud storage buckets list --project="$PROJECT_ID" --format="value(name)" 2>/dev/null | head -n 1)

echo -e "  ${DIM}──────────────────────────────────────────────────────────────────────────${RESET}"
echo -e "  ${BRIGHT_CYAN}◈ Project ID :${RESET} ${GOLD}${PROJECT_ID}${RESET}   ${BRIGHT_CYAN}◈ User :${RESET} ${GREEN}${STUDENT_USERNAME}${RESET}"
echo -e "  ${BRIGHT_CYAN}◈ Region     :${RESET} ${GREEN}${REGION}${RESET}   ${BRIGHT_CYAN}◈ Zone :${RESET} ${GREEN}${ZONE}${RESET}"
echo -e "  ${BRIGHT_CYAN}◈ Paste Mode :${RESET} ${GREEN}Unlimited Buffer Editor (Zero Terminal Close)${RESET}"
echo -e "  ${DIM}──────────────────────────────────────────────────────────────────────────${RESET}\n"

# ==============================================================================
# 3. DEDICATED FAST MODULES
# ==============================================================================
lab_GSP540() {
  curl -sL https://raw.githubusercontent.com/yashwantsingh4115/GOOGLE-ADK-CHALLENGE-LAB-GSP540/main/setup.sh -o /tmp/gsp540.sh && bash /tmp/gsp540.sh
}

# ==============================================================================
# 4. MAIN CONTINUOUS LOOP (Unlimited Paste via Nano Editor)
# ==============================================================================
while true; do
  > /tmp/lab_instructions.txt
  echo -e "${MAGENTA}📋 UNLIMITED LAB PASTE EDITOR${RESET}"
  echo -e "   1. Press ${GOLD}Enter${RESET} to open the paste editor."
  echo -e "   2. Paste your entire lab page (${BOLD}Ctrl+V${RESET} — unlimited lines supported)."
  echo -e "   3. Press ${GOLD}Ctrl+X${RESET} → then ${GOLD}Y${RESET} → then ${GOLD}Enter${RESET} to auto-solve!\n"
  read -rp "$(echo -e "${CYAN}▶ Press Enter now to open editor...${RESET}")" _

  if command -v nano >/dev/null 2>&1; then
    nano -t /tmp/lab_instructions.txt
  else
    vi /tmp/lab_instructions.txt
  fi

  LAB_TEXT=$(cat /tmp/lab_instructions.txt 2>/dev/null)
  if [ -z "$LAB_TEXT" ]; then
    echo -e "\n${GOLD}⚠ File is empty. Paste lab content inside the editor before saving.${RESET}\n"
    read -rp "$(echo -e "${GOLD}Try again? (Y/n): ${RESET}")" RETRY
    [[ "$RETRY" =~ ^[Nn]$ ]] && break
    continue
  fi

  # Auto-route GSP540
  if echo "$LAB_TEXT" | grep -qi "GSP540\|my_google_search_agent\|geo_validator"; then
    echo -e "\n${GREEN}✔ Auto-Detected Lab GSP540 — Launching dedicated ADK module...${RESET}\n"
    lab_GSP540
  else
    rm -f /tmp/lab_plan.json

    parse_lab_offline() {
      python3 - << 'EOF'
import os, re, json

project_id = os.environ["PROJECT_ID"]
region = os.environ["REGION"]
zone = os.environ["ZONE"]
bucket = os.environ.get("BUCKET_NAME", f"{project_id}-bucket")
username = os.environ.get("STUDENT_USERNAME", "")
password = os.environ.get("STUDENT_PASSWORD", "")
lab_text = open("/tmp/lab_instructions.txt", encoding="utf-8", errors="ignore").read()

plan = None

# ------------------------------------------------------------------------------
# MODULE A: GSP314 — Set Up a Google Cloud Network: Challenge Lab
# ------------------------------------------------------------------------------
if "GSP314" in lab_text or "Set Up a Google Cloud Network: Challenge Lab" in lab_text:
    vpc = re.search(r"VPC network named\s+([a-z0-9-]+)", lab_text)
    sub_a = re.search(r"subnets:\s*([a-z0-9-]+)\s+and\s+([a-z0-9-]+)", lab_text)
    fw_ssh = re.search(r"firewall rule named\s+([a-z0-9-]+-ssh)", lab_text)
    fw_rdp = re.search(r"firewall rule named\s+([a-z0-9-]+-rdp)", lab_text)
    fw_icmp = re.search(r"firewall rule named\s+([a-z0-9-]+-icmp)", lab_text)

    r2 = re.findall(r"set the region to\s+([a-z0-9-]+).*?IPv4 range to\s+([0-9./]+)", lab_text, re.S)
    reg1, cidr1 = (r2[0][0], r2[0][1]) if len(r2) >= 1 else ("us-west1", "10.10.10.0/24")
    reg2, cidr2 = (r2[1][0], r2[1][1]) if len(r2) >= 2 else ("us-central1", "10.10.20.0/24")

    z1_m = re.search(r"us-test-01.*?zone to\s+([a-z0-9-]+)", lab_text, re.S)
    z2_m = re.search(r"us-test-02.*?zone to\s+([a-z0-9-]+)", lab_text, re.S)
    z1 = z1_m.group(1) if z1_m else f"{reg1}-b"
    z2 = z2_m.group(1) if z2_m else f"{reg2}-a"

    if vpc and sub_a and fw_ssh and fw_rdp and fw_icmp:
        v_name = vpc.group(1)
        s1_name, s2_name = sub_a.group(1), sub_a.group(2)
        plan = {
            "lab_id": "GSP314",
            "lab_title": "Set Up a Google Cloud Network: Challenge Lab",
            "tasks": [
                {
                    "task_number": 1,
                    "title": f"Create VPC ({v_name}) & Subnets ({s1_name}, {s2_name})",
                    "commands": [
                        f"gcloud compute networks create {v_name} --subnet-mode=custom --bgp-routing-mode=regional",
                        f"gcloud compute networks subnets create {s1_name} --network={v_name} --region={reg1} --range={cidr1} --stack-type=IPV4_ONLY",
                        f"gcloud compute networks subnets create {s2_name} --network={v_name} --region={reg2} --range={cidr2} --stack-type=IPV4_ONLY",
                    ],
                    "verify_command": f"gcloud compute networks describe {v_name} --format='value(name)'",
                },
                {
                    "task_number": 2,
                    "title": "Create SSH, RDP & ICMP Firewall Rules",
                    "commands": [
                        f"gcloud compute firewall-rules create {fw_ssh.group(1)} --network={v_name} --priority=1000 --direction=INGRESS --action=ALLOW --rules=tcp:22 --source-ranges=0.0.0.0/0",
                        f"gcloud compute firewall-rules create {fw_rdp.group(1)} --network={v_name} --priority=65535 --direction=INGRESS --action=ALLOW --rules=tcp:3389 --source-ranges=0.0.0.0/24",
                        f"gcloud compute firewall-rules create {fw_icmp.group(1)} --network={v_name} --priority=1000 --direction=INGRESS --action=ALLOW --rules=icmp --source-ranges={cidr1},{cidr2}",
                    ],
                    "verify_command": f"gcloud compute firewall-rules list --filter='network:{v_name}' --format='value(name)'",
                },
                {
                    "task_number": 3,
                    "title": f"Launch VMs (us-test-01 in {z1}, us-test-02 in {z2}) & Verify Ping",
                    "commands": [
                        f"gcloud compute instances create us-test-01 --zone={z1} --machine-type=e2-standard-2 --subnet={s1_name}",
                        f"gcloud compute instances create us-test-02 --zone={z2} --machine-type=e2-standard-2 --subnet={s2_name}",
                        "sleep 15",
                        f"gcloud compute ssh us-test-01 --zone={z1} --quiet --command='ping -c 3 us-test-02.{z2}'",
                    ],
                    "verify_command": "gcloud compute instances list --format='value(name)'",
                },
            ],
        }

# ------------------------------------------------------------------------------
# MODULE B: GSP313 — Create and Manage Cloud Resources: Challenge Lab
# ------------------------------------------------------------------------------
elif "GSP313" in lab_text or "Create and Manage Cloud Resources: Challenge Lab" in lab_text:
    vm_m = re.search(r"instance name:\s*([a-z0-9-]+)", lab_text, re.I)
    fw_m = re.search(r"firewall rule.*?:\s*([a-z0-9-]+)", lab_text, re.I)
    vm_name = vm_m.group(1) if vm_m else "nucleus-jumphost-1"
    fw_name = fw_m.group(1) if fw_m else "accept-tcp-rule-1"
    plan = {
        "lab_id": "GSP313",
        "lab_title": "Create and Manage Cloud Resources: Challenge Lab",
        "tasks": [
            {
                "task_number": 1,
                "title": f"Create Jumphost VM ({vm_name})",
                "commands": [
                    f"gcloud compute instances create {vm_name} --zone={zone} --machine-type=e2-micro"
                ],
                "verify_command": f"gcloud compute instances describe {vm_name} --zone={zone} --format='value(name)'",
            },
            {
                "task_number": 2,
                "title": "Deploy NGINX Managed Instance Group & HTTP Load Balancer",
                "commands": [
                    "cat << 'STARTUP' > /tmp/startup.sh\n#! /bin/bash\napt-get update\napt-get install -y nginx\nservice nginx start\nsed -i -- 's/nginx/Google Cloud Platform - '\"$HOSTNAME\"'/g' /var/www/html/index.nginx-debian.html\nSTARTUP",
                    f"gcloud compute instance-templates create web-server-template --region={region} --machine-type=e2-micro --metadata-from-file=startup-script=/tmp/startup.sh --tags=http-server",
                    f"gcloud compute target-pools create nginx-pool --region={region}",
                    f"gcloud compute instance-groups managed create web-server-group --base-instance-name=web-server --size=2 --template=web-server-template --target-pool=nginx-pool --zone={zone}",
                    f"gcloud compute firewall-rules create {fw_name} --allow=tcp:80 --target-tags=http-server",
                    f"gcloud compute http-health-checks create http-basic-check",
                    f"gcloud compute instance-groups managed set-named-ports web-server-group --named-ports=http:80 --zone={zone}",
                    f"gcloud compute backend-services create web-server-backend --protocol=HTTP --http-health-checks=http-basic-check --global",
                    f"gcloud compute backend-services add-backend web-server-backend --instance-group=web-server-group --instance-group-zone={zone} --global",
                    f"gcloud compute url-maps create web-server-map --default-service=web-server-backend",
                    f"gcloud compute target-http-proxies create http-lb-proxy --url-map=web-server-map",
                    f"gcloud compute forwarding-rules create http-content-rule --global --target-http-proxy=http-lb-proxy --ports=80",
                ],
                "verify_command": "gcloud compute forwarding-rules list --format='value(name)'",
            },
        ],
    }

# ------------------------------------------------------------------------------
# MODULE C: UNIVERSAL SAFE CLI EXTRACTOR (Works on ANY Guided Lab)
# ------------------------------------------------------------------------------
if plan is None:
    id_m = re.search(r"\b(GSP\d+|ARC\d+|LAB\d+)\b", lab_text)
    lab_id = id_m.group(1) if id_m else "GUIDED-LAB"

    joined_text = re.sub(r"\\\s*\n\s*", " ", lab_text)
    cli_prefixes = (
        "gcloud ", "bq ", "gsutil ", "kubectl ", "terraform ", "curl ",
        "git ", "mkdir ", "export ", "pip ", "pip3 ",
        "python ", "python3 ", "npm ", "docker ", "helm ", "chmod ", "cp ", "mv "
    )
    blocked_words = ("exit", "logout", "reboot", "shutdown", "poweroff", "kill ")

    extracted = []
    for raw_line in joined_text.splitlines():
        line = raw_line.strip()
        if any(line.startswith(p) for p in cli_prefixes):
            if any(b in line.lower() for b in blocked_words):
                continue
            replacements = {
                "<PROJECT_ID>": project_id, "[PROJECT_ID]": project_id, "YOUR_PROJECT_ID": project_id,
                "<YOUR_PROJECT_ID>": project_id, "$DEVSHELL_PROJECT_ID": project_id,
                "<REGION>": region, "[REGION]": region, "YOUR_REGION": region,
                "<ZONE>": zone, "[ZONE]": zone, "YOUR_ZONE": zone,
                "<BUCKET_NAME>": bucket, "[BUCKET_NAME]": bucket, "YOUR_BUCKET_NAME": bucket,
                "<USERNAME>": username, "[USERNAME]": username,
                "<PASSWORD>": password, "[PASSWORD]": password,
            }
            for k, v in replacements.items():
                line = line.replace(k, v)
            if line not in extracted:
                extracted.append(line)

    if extracted:
        plan = {
            "lab_id": lab_id,
            "lab_title": "Auto-Extracted Lab Commands",
            "tasks": [
                {
                    "task_number": 1,
                    "title": f"Execute {len(extracted)} Extracted Lab Commands",
                    "commands": extracted,
                    "verify_command": "",
                }
            ],
        }

if plan:
    open("/tmp/lab_plan.json", "w").write(json.dumps(plan, indent=2))
EOF
    }

    run_step "Parsing lab instructions safely" parse_lab_offline

    if [ ! -s /tmp/lab_plan.json ]; then
      echo -e "\n${GOLD}⚠ No direct CLI commands matched in this lab text (likely a Challenge or GUI lab).${RESET}"
    else
      python3 - << 'EOF'
import json, subprocess

CYAN, MAGENTA, GOLD, GREEN, DIM, BOLD, RESET = (
    "\033[1;36m", "\033[1;35m", "\033[1;33m", "\033[1;32m", "\033[2;37m", "\033[1m", "\033[0m"
)

plan = json.load(open("/tmp/lab_plan.json"))
print(f"\n{CYAN}{'='*74}{RESET}")
print(f"{BOLD}  🚀 DETECTED LAB: {GOLD}{plan.get('lab_id')} — {plan.get('lab_title')}{RESET}")
print(f"{CYAN}{'='*74}{RESET}\n")

for task in plan.get("tasks", []):
    num = task.get("task_number")
    title = task.get("title")
    print(f"{MAGENTA}[Task {num}]{RESET} {BOLD}{title}{RESET}")

    for cmd in task.get("commands", []):
        print(f"  {DIM}▶ {cmd}{RESET}")
        proc = subprocess.run(["bash", "-c", cmd], text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if proc.returncode == 0:
            print(f"  {GREEN}✔ Executed{RESET}")
        else:
            err = (proc.stdout or "").strip().splitlines()
            last_line = err[-1][:140] if err else "Unknown error"
            print(f"  {GOLD}⚠ Warning ({proc.returncode}): {last_line}{RESET}")

    v_cmd = task.get("verify_command")
    if v_cmd:
        v_proc = subprocess.run(["bash", "-c", v_cmd], text=True, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        status = f"{GREEN}VERIFIED{RESET}" if (v_proc.returncode == 0 and v_proc.stdout.strip()) else f"{GOLD}CHECK CONSOLE{RESET}"
        print(f"  {CYAN}◈ Status:{RESET} {status}\n")

print(f"{GREEN}✅ Run finished! Click 'Check my progress' on Google Skills.{RESET}")
EOF
    fi
  fi

  echo ""
  read -rp "$(echo -e "${GOLD}Do you want to paste/run another lab? (y/N): ${RESET}")" AGAIN
  [[ ! "$AGAIN" =~ ^[Yy]$ ]] && break
  echo ""
done
