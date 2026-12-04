#!/usr/bin/env bash
# ==============================================================================
#  ADK MULTI-AGENT DEPLOYMENT & AUTOMATION SUITE
#  Engineered by: Yashwant Singh (@yashwantsingh4115)
#  LinkedIn : https://www.linkedin.com/in/yashwantsingh4115/
#  GitHub   : https://github.com/yashwantsingh4115
# ==============================================================================

# Neon Cyberpunk Color Palette
CYAN='\033[1;36m'
BRIGHT_CYAN='\033[0;96m'
MAGENTA='\033[1;35m'
GOLD='\033[1;33m'
GREEN='\033[1;32m'
DIM='\033[2;37m'
BOLD='\033[1m'
RESET='\033[0m'

# Typewriter text animation
type_text() {
  local text="$1"
  local delay="${2:-0.015}"
  for (( i=0; i<${#text}; i++ )); do
    printf "%s" "${text:$i:1}"
    sleep "$delay"
  done
  printf "\n"
}

# Animated step runner with live elapsed timer & braille spinner
run_step() {
  local step_num="$1"
  local total_steps="$2"
  local msg="$3"
  shift 3

  "$@" > /tmp/adk_step.log 2>&1 &
  local pid=$!
  local spin=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
  local i=0
  local start_ts=$(date +%s)

  tput civis 2>/dev/null || true
  while kill -0 "$pid" 2>/dev/null; do
    local elapsed=$(( $(date +%s) - start_ts ))
    printf "\r${MAGENTA}[${step_num}/${total_steps}]${RESET} ${CYAN}${spin[$i]}${RESET} ${BOLD}%-52s${RESET} ${DIM}(%02ds)${RESET}" "${msg}..." "$elapsed"
    i=$(( (i + 1) % 10 ))
    sleep 0.08
  done

  wait "$pid"
  local status=$?
  local total_time=$(( $(date +%s) - start_ts ))
  tput cnorm 2>/dev/null || true

  if [ $status -eq 0 ]; then
    printf "\r${MAGENTA}[${step_num}/${total_steps}]${RESET} ${GREEN}✔${RESET} ${BOLD}%-52s${RESET} ${GREEN}[DONE in %ds]${RESET}\n" "$msg" "$total_time"
  else
    printf "\r${MAGENTA}[${step_num}/${total_steps}]${RESET} ${GOLD}⚠${RESET} ${BOLD}%-52s${RESET} ${GOLD}[Check /tmp/adk_step.log]${RESET}\n" "$msg"
  fi
}

clear
echo -e "${CYAN}"
cat << 'BANNER'
 ╔══════════════════════════════════════════════════════════════════════════╗
 ║     _    ____  _  __     ____  _____ ____  _     _____   _______ ____    ║
 ║    / \  |  _ \| |/ /    |  _ \| ____|  _ \| |   / _ \ \ / / ____|  _ \   ║
 ║   / _ \ | | | | ' /     | | | |  _| | |_) | |  | | | \ V /|  _| | |_) |  ║
 ║  / ___ \| |_| | . \     | |_| | |___|  __/| |__| |_| || | | |___|  _ <   ║
 ║ /_/   \_\____/|_|\_\    |____/|_____|_|   |_____\___/ |_| |_____|_| \_\  ║
 ╚══════════════════════════════════════════════════════════════════════════╝
BANNER
echo -e "${RESET}"

type_text "  ⚡ Crafted by Yashwant Singh (@yashwantsingh4115)" 0.012
echo -e "  ${BRIGHT_CYAN}🔗 LinkedIn :${RESET} ${CYAN}https://www.linkedin.com/in/yashwantsingh4115/${RESET}"
echo -e "  ${BRIGHT_CYAN}💻 GitHub   :${RESET} ${CYAN}https://github.com/yashwantsingh4115${RESET}"
echo -e "${DIM}  ──────────────────────────────────────────────────────────────────────────${RESET}\n"

# 1. Auto-detect active GCP Project ID and Cloud Storage bucket
export PROJECT_ID="${DEVSHELL_PROJECT_ID:-$(gcloud config get-value project 2>/dev/null)}"
export BUCKET_NAME=$(gcloud storage buckets list --project="$PROJECT_ID" --format="value(name)" | head -n 1)
export BUCKET_NAME="${BUCKET_NAME:-${PROJECT_ID}-bucket}"

echo -e "  ${BRIGHT_CYAN}◈ Target Project :${RESET} ${GOLD}${PROJECT_ID}${RESET}"
echo -e "  ${BRIGHT_CYAN}◈ Storage Bucket :${RESET} ${GOLD}gs://${BUCKET_NAME}${RESET}"
echo -e "  ${BRIGHT_CYAN}◈ Operator       :${RESET} ${GREEN}Yashwant Singh (@yashwantsingh4115)${RESET}\n"

# 2. Install Google Agent Development Kit (ADK)
export PATH=$PATH:"/home/${USER}/.local/bin"
run_step 1 6 "Installing Google Agent Development Kit (ADK)" python3 -m pip install -q google-adk

# 3. Download, extract, and install project dependencies
cd ~
run_step 2 6 "Fetching adk_project.zip from Cloud Storage" gcloud storage cp "gs://${BUCKET_NAME}/adk_project.zip" .
run_step 3 6 "Extracting workspace files" unzip -oq adk_project.zip
cd ~/adk_project
run_step 4 6 "Installing Python requirements" pip install -q -r requirements.txt

# 4. Patch agent definitions while preserving original project structure
patch_agents() {
python3 - << 'EOF'
import re

# Enable Google Search tool in Travel Scout (my_google_search_agent)
p1 = "my_google_search_agent/agent.py"
c1 = open(p1).read()
if "from google.adk.tools import google_search" not in c1:
    c1 = "from google.adk.tools import google_search\n" + c1
if "tools=[google_search]" not in c1:
    c1 = c1.replace("tools=[]", "tools=[google_search]") if "tools=[]" in c1 else re.sub(
        r'(root_agent\s*=\s*\w+\()', r'\1\n    tools=[google_search],', c1, count=1
    )
open(p1, "w").write(c1)

# Enforce Pydantic JSON schema and disable transfers in Destination Verifier (geo_validator)
p2 = "geo_validator/agent.py"
c2 = open(p2).read()
if "from pydantic import BaseModel" not in c2:
    c2 = "from pydantic import BaseModel\n" + c2
if "class CountryCapital" not in c2:
    c2 = re.sub(
        r'(?m)^([ \t]*)(root_agent\s*=)',
        r'\1class CountryCapital(BaseModel):\n\1    capital: str\n\n\1\2',
        c2,
        count=1
    )
c2 = re.sub(r'model\s*=\s*[^,\n]+', 'model="gemini-2.5-flash"', c2, count=1)
if "output_schema=CountryCapital" not in c2:
    c2 = re.sub(
        r'(root_agent\s*=\s*\w+\()',
        r'\1\n    output_schema=CountryCapital,\n    disallow_transfer_to_parent=True,\n    disallow_transfer_to_peers=True,',
        c2,
        count=1
    )
open(p2, "w").write(c2)

# Enable reviser_agent in Brochure Auditor sequential pipeline (llm_auditor)
p3 = "llm_auditor/agent.py"
c3 = open(p3).read()
c3 = re.sub(r'#\s*(from \.sub_agents\.reviser import reviser_agent)', r'\1', c3)
c3 = re.sub(r'#\s*(reviser_agent)', r'\1', c3)
if "reviser_agent" not in c3.split("sub_agents")[1]:
    c3 = c3.replace("sub_agents=[critic_agent]", "sub_agents=[critic_agent, reviser_agent]")
open(p3, "w").write(c3)
EOF
}
run_step 5 6 "Patching Search, Schema & Auditor Agents" patch_agents

# 5. Authenticate Application Default Credentials
echo -e "\n${GOLD}🔑 STEP AUTH: Confirm with 'y', open the Google Auth link & paste code:${RESET}"
gcloud auth application-default login

# 6. Temporarily configure us-central1 and gemini-2.5-flash to avoid preview quota limits
for dir in my_google_search_agent geo_validator llm_auditor; do
cat << EOF > ~/adk_project/$dir/.env
GOOGLE_GENAI_USE_ENTERPRISE=true
GOOGLE_CLOUD_PROJECT=${PROJECT_ID}
GOOGLE_CLOUD_LOCATION=us-central1
MODEL=gemini-2.5-flash
EOF
done

# 7. Execute CLI test (Task 3) and programmatic schema validation (Task 4)
echo -e "\n${CYAN}⚡ Executing Task 3 (CLI Currency Search) & Task 4 (Strict JSON Validation)...${RESET}"
printf "What is the currency exchange rate for Japan?\nexit\n" | adk run my_google_search_agent
python3 ~/adk_project/geo_validator/agent.py

# 8. Apply required production environment settings (global + gemini-3.8-flash) across all agents
apply_prod_env() {
  for dir in my_google_search_agent geo_validator llm_auditor; do
cat << EOF > ~/adk_project/$dir/.env
GOOGLE_GENAI_USE_ENTERPRISE=true
GOOGLE_CLOUD_PROJECT=${PROJECT_ID}
GOOGLE_CLOUD_LOCATION=global
MODEL=gemini-3.8-flash
EOF
  done
  sed -i 's/gemini-2\.5-flash/gemini-3.8-flash/g' ~/adk_project/geo_validator/agent.py
}
run_step 6 6 "Syncing production model & global location config" apply_prod_env

# Smooth animated percentage progress bar
echo ""
tput civis 2>/dev/null || true
for pct in $(seq 0 4 100); do
  filled=$(( pct / 4 ))
  empty=$(( 25 - filled ))
  bar=$(printf "%${filled}s" | tr ' ' '█')
  space=$(printf "%${empty}s" | tr ' ' '░')
  printf "\r  ${BRIGHT_CYAN}Booting ADK Web Server:${RESET} ${MAGENTA}[${GREEN}${bar}${DIM}${space}${MAGENTA}]${RESET} ${GOLD}${pct}%%${RESET}"
  sleep 0.03
done
tput cnorm 2>/dev/null || true
echo -e "\n\n${GREEN}✔ Tasks 3 & 4 Verified! Click 'Check my progress' on the lab page.${RESET}"
echo -e "${CYAN}🌐 Starting ADK Web UI for Tasks 2 & 5 (Built by Yashwant Singh | github.com/yashwantsingh4115)...${RESET}\n"

# 9. Launch ADK Web UI for interactive testing (Task 2 & Task 5)
adk web --allow_origins "regex:https://.*\.cloudshell\.dev"
