# Dockerfile USER Checker
.

---

## steps

- Scans **all repos** inside a GitLab group  
- Downloads each repository’s **Dockerfile**  
- Detects if a **USER instruction** exists  
- Extracts the **username/UID** (`USER app`, `USER 1001`, etc.)  
- Saves results into a structured `results.json`  
- Runs using **GitLab CI**  
 

---

## Project Files

```
dockerfile-check/
│
├── scan.sh
├── .gitlab-ci.yml
└── README.md
```

---

## Requirements

### GitLab CI Variable
Create CI/CD variable:

```
GITLAB_TOKEN
```

With permissions:

- `read_api`
- `read_repository`

---

## Setup

### 1. Set Your GitLab Group ID
Edit `scan.sh`:

```bash
GROUP_ID="123456"
```

Replace with your actual GitLab Group ID.

---

### 2. Ensure `scan.sh` is executable

```bash
chmod +x scan.sh
```

---


---

## How It Works

###  `scan.sh`
It:

1. Lists all projects using GitLab API  
2. For each project:
   - Tries to download the Dockerfile  
   - Checks for a USER instruction  
   - If present → extracts username  
3. Writes output into `results.json`

---

## Example Output (`results.json`)

```json
[
  {
    "project": "group/api",
    "status": "HAS_USER",
    "user": "app"
  },
  {
    "project": "group/frontend",
    "status": "NO_USER",
    "user": ""
  },
  {
    "project": "group/infra",
    "status": "NO_DOCKERFILE",
    "user": ""
  }
]
```

---

## GitLab CI File

```yaml
stages: [scan]

scan_users:
  stage: scan
  image: alpine:latest

  before_script:
    - apk add --no-cache curl jq bash
    - chmod +x scan.sh

  script:
    - echo "🚀 Running USER scanner..."
    - ./scan.sh

  artifacts:
    paths:
      - results.json
    when: always
    expire_in: 7 days

  only:
    - schedules
    - manual
```

---

## scan.sh (Summary)

- Fetches Dockerfiles  
- Checks for USER  
- Extracts username  
- Saves results in JSON  

---

