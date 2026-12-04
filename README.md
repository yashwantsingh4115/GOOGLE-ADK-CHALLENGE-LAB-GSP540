# 🚀 GOOGLE-ADK-CHALLENGE-LAB-GSP540

[![Google Cloud](https://img.shields.io/badge/Google_Cloud-Vertex_AI-4285F4?style=for-the-badge&logo=googlecloud&logoColor=white)](https://cloud.google.com/)
[![Google ADK](https://img.shields.io/badge/Google_ADK-Multi--Agent-34A853?style=for-the-badge&logo=google&logoColor=white)](https://google.github.io/adk-docs/)
[![Python](https://img.shields.io/badge/Python-3.12+-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![Shell Script](https://img.shields.io/badge/Bash-Automated-121011?style=for-the-badge&logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)

An automated setup, agent-patching, and verification suite for the **Engineer AI Agents with Agent Development Kit (ADK): Challenge Lab (GSP540)** on Google Cloud.

---

## ✨ Key Highlights

- **Zero-Config Environment Detection:** Automatically resolves the active GCP Project ID (`DEVSHELL_PROJECT_ID`) and Cloud Storage bucket without manual edits.
- **Non-Destructive Agent Patching:** Preserves original workspace callbacks and session architecture while configuring:
  - **`my_google_search_agent` (Travel Scout):** Enables real-time web grounding via `google_search`.
  - **`geo_validator` (Destination Verifier):** Enforces strict JSON responses via Pydantic `BaseModel` (`CountryCapital`) and disables cross-agent transfers.
  - **`llm_auditor` (Brochure Auditor):** Restores the full two-stage `SequentialAgent` pipeline (`critic_agent` → `reviser_agent`).
- **429 Quota Mitigation:** Executes CLI and programmatic validations cleanly against regional quota pools before syncing production `global` and `gemini-3.8-flash` settings.
- **Interactive CLI Experience:** Features live braille spinners, elapsed timers, and a real-time progress bar.

---

## 📂 Repository Structure

```text
GOOGLE-ADK-CHALLENGE-LAB-GSP540/
├── setup.sh                                        # Main zero-config automation script
├── GSP540_ADK_Challenge_Lab_Solution_YashwantSingh.pdf  # Reference documentation
└── README.md                                       # Project overview
