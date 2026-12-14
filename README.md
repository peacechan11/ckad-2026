# CKAD 2026 — Killercoda Practice Labs (Questions 1–17)

Hands-on CKAD practice labs for the **Killercoda Kubernetes Playground** (`https://github.com/peacechan11/ckad-2026`).

## Repository Structure

Each question has its own folder named `Question-X` (`Question-1` through `Question-17`), containing:
- `Question.bash` — The lab task description
- `LabSetUp.bash` — Executable script to prepare the lab environment
- `SolutionNotes.bash` — Step-by-step solution commands
- `validate.sh` — Executable script to validate your solution

## Questions Overview

| Question | Topic |
|---|---|
| `Question-1` | Ingress with Path Rewrite (`external-ingress` in `external`) |
| `Question-2` | NetworkPolicy Pod Label Access (`app-connector` in `netpol-lab`) |
| `Question-3` | RBAC ServiceAccount & RoleBinding (`scraper` in `cute-panda`) |
| `Question-4` | CronJob & Manual Job (`dns-checker` in `cron-ops`) |
| `Question-5` | Troubleshoot Service & Ingress Misconfiguration (`web-ingress` in `app-routing`) |
| `Question-6` | Deployment Rolling Update & Rollback (`nginx-frontend` in `webteam`) |
| `Question-7` | Canary Deployment Traffic Split (`swift-birds`) |
| `Question-8` | Scale, Label & Expose Deployment as NodePort (`web-frontend` in `app-team`) |
| `Question-9` | Fix Deprecated Kubernetes API & Deploy (`legacy-web` in `sandstone`) |
| `Question-10` | Add HTTP Readiness Probe (`web-probe` in `staging-ops`) |
| `Question-11` | RBAC Troubleshooting — Find Correct ServiceAccount (`eagle-deployment` in `falcon`) |
| `Question-12` | Move Hardcoded Env Vars to Secret (`postgres-creds` in `data-layer`) |
| `Question-13` | Fix LimitRange Memory Violation (`cache-db` in `ironclad`) |
| `Question-14` | Build & Export Container Image in OCI Format (`/ckad/app-build/webapp-2.1.tar`) |
| `Question-15` | Resource Requests, Limits & ResourceQuota (`nginx-resources` in `pod-resources`) |
| `Question-16` | Container SecurityContext (`api-broker` in `secure-zone`) |
| `Question-17` | Update Container Name & Image on Paused Deployment (`alpine-runner` in `rapid-fire`) |

## How to Use in Killercoda

1. Open a Kubernetes Playground (e.g., https://killercoda.com/playgrounds/scenario/ckad).
2. Clone this repository:
   ```bash
   git clone https://github.com/peacechan11/ckad-2026.git
   cd ckad-2026
   ```
3. Make the question scripts executable and run setup (example for Question 1):
   ```bash
   chmod +x Question-1/LabSetUp.bash Question-1/validate.sh
   ./Question-1/LabSetUp.bash
   ```
4. Read the question:
   ```bash
   cat Question-1/Question.bash
   ```
5. Solve the task in the terminal.
6. Validate your answer:
   ```bash
   ./Question-1/validate.sh
   ```
7. *(Optional)* View solution hints:
   ```bash
   cat Question-1/SolutionNotes.bash
   ```
