<div align="center">

<!-- Animated Wave Header -->
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:00f2fe,50:4facfe,100:a855f7&height=210&section=header&text=GOOGLE-ADK-CHALLENGE-LAB-GSP540&fontSize=34&fontColor=ffffff&fontAlignY=38&desc=Automated%20Multi-Agent%20Deployment%20%26%20Verification%20Suite&descAlignY=58&descSize=16&animation=fadeIn" width="100%" />

<!-- Typing SVG Animation -->
<a href="https://github.com/yashwantsingh4115/GOOGLE-ADK-CHALLENGE-LAB-GSP540">
  <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=20&duration=3000&pause=1000&color=00F2FE&center=true&vCenter=true&multiline=true&repeat=true&width=780&height=70&lines=⚡+Zero-Config+GCP+Project+%26+Bucket+Auto-Detection;🤖+Travel+Scout+%7C+Destination+Verifier+%7C+Brochure+Auditor" alt="Typing SVG" />
</a>

<br/>

<!-- Status & Tech Badges -->
![Google Cloud](https://img.shields.io/badge/Google_Cloud-Vertex_AI-4285F4?style=for-the-badge&logo=googlecloud&logoColor=white)
![Google ADK](https://img.shields.io/badge/Google_ADK-Multi--Agent-34A853?style=for-the-badge&logo=google&logoColor=white)
![Gemini](https://img.shields.io/badge/Gemini-3.8_Flash-8E75B2?style=for-the-badge&logo=googlegemini&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.12+-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-CLI_Animated-121011?style=for-the-badge&logo=gnubash&logoColor=white)

</div>

<!-- Animated Rainbow Divider -->
<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif" width="100%" />

## 🌟 Overview

**`GOOGLE-ADK-CHALLENGE-LAB-GSP540`** is a production-grade automation suite built for Google Cloud's **Engineer AI Agents with Agent Development Kit (ADK): Challenge Lab (GSP540)**. It eliminates manual file editing, resolves regional `429 RESOURCE_EXHAUSTED` quota bottlenecks, and patches all three multi-agent modules while keeping the original workspace architecture intact.

---

## 🧠 Multi-Agent Architecture

| Agent Module | Role | Core Capabilities & Enhancements |
| :--- | :--- | :--- |
| **`my_google_search_agent`** | **Travel Scout** | Grounded real-time web retrieval powered by the built-in `google_search` tool for live travel updates and currency rates. |
| **`geo_validator`** | **Destination Verifier** | Enforces strict structured JSON output (`{"capital": "..."}`) using a Pydantic `BaseModel` (`CountryCapital`) with parent/peer transfers disabled. |
| **`llm_auditor`** | **Brochure Auditor** | Two-stage `SequentialAgent` pipeline pairing `critic_agent` (fact-checking) with `reviser_agent` (automated claim correction). |

---

## ✨ What Makes This Suite Stand Out

- 🔍 **Zero-Config Auto-Detection:** Dynamically resolves `DEVSHELL_PROJECT_ID` and the active Cloud Storage bucket without touching a single line of code.
- 🛡️ **Non-Destructive AST/Regex Patching:** Injects schemas, tools, and sub-agents directly into original lab templates without stripping Cloud Logging callbacks.
- ⚡ **Smart 429 Quota Bypass:** Executes CLI and programmatic checks cleanly against `us-central1` (`gemini-2.5-flash`) before syncing required `global` (`gemini-3.8-flash`) production configs.
- 🎨 **Cyberpunk Terminal UI:** Built-in ASCII banner, typewriter intro, live braille spinners, elapsed step timers, and a smooth percentage progress bar.

---

## 💻 Live Terminal Preview

```text
 ╔══════════════════════════════════════════════════════════════════════════╗
 ║     _    ____  _  __     ____  _____ ____  _     _____   _______ ____    ║
 ║    / \  |  _ \| |/ /    |  _ \| ____|  _ \| |   / _ \ \ / / ____|  _ \   ║
 ║   / _ \ | | | | ' /     | | | |  _| | |_) | |  | | | \ V /|  _| | |_) |  ║
 ║  / ___ \| |_| | . \     | |_| | |___|  __/| |__| |_| || | | |___|  _ <   ║
 ║ /_/   \_\____/|_|\_\    |____/|_____|_|   |_____\___/ |_| |_____|_| \_\  ║
 ╚══════════════════════════════════════════════════════════════════════════╝
  ⚡ Crafted by Yashwant Singh (@yashwantsingh4115)
  🔗 LinkedIn : [https://www.linkedin.com/in/yashwantsingh4115/](https://www.linkedin.com/in/yashwantsingh4115/)
  💻 GitHub   : [https://github.com/yashwantsingh4115](https://github.com/yashwantsingh4115)

[1/6] ✔ Installing Google Agent Development Kit (ADK)          [DONE in 6s]
[2/6] ✔ Fetching adk_project.zip from Cloud Storage            [DONE in 2s]
[3/6] ✔ Extracting workspace files                             [DONE in 1s]
[4/6] ✔ Installing Python requirements                         [DONE in 4s]
[5/6] ✔ Patching Search, Schema & Auditor Agents               [DONE in 1s]
[6/6] ✔ Syncing production model & global location config      [DONE in 1s]

  Booting ADK Web Server: [█████████████████████████] 100%
