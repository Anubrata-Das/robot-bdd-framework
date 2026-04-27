# 🤖 Robot Framework API Testing — Enterprise Edition

An **enterprise-level** API testing framework built with **Robot Framework**, featuring BDD support, environment-aware configuration, custom Python libraries, CI/CD integration, and production-grade project structure.

Built for **real-world projects** using the free [JSONPlaceholder API](https://jsonplaceholder.typicode.com/).

---

## 📁 Project Structure

```
robot-api-testing-demo/
├── .github/
│   └── workflows/
│       └── api_tests.yml               # CI/CD pipeline (GitHub Actions)
├── config/
│   ├── __init__.py
│   ├── config_manager.py               # YAML config loader (RF + Python)
│   └── environments/
│       ├── dev.yaml                     # Development environment
│       ├── staging.yaml                 # Staging environment
│       ├── prod.yaml                    # Production (read-only guards)
│       └── local.yaml                   # Local developer overrides
├── data/
│   ├── schemas/
│   │   ├── post_schema.json             # JSON schema for posts
│   │   ├── user_schema.json             # JSON schema for users
│   │   └── comment_schema.json          # JSON schema for comments
│   └── test_payloads/
│       ├── posts.json                   # Static post test data
│       └── users.json                   # Static user test data
├── libraries/
│   ├── __init__.py
│   ├── api_client.py                    # Custom HTTP client (auth, logging)
│   ├── data_generator.py               # Dynamic test data factory
│   ├── json_validator.py               # Schema validation library
│   ├── response_handler.py             # Response parsing & comparison
│   └── retry_handler.py                # Retry logic with backoff
├── listeners/
│   ├── __init__.py
│   └── custom_listener.py              # Execution summary & JSON reports
├── resources/
│   ├── variables.py                     # Config-aware variable loader
│   ├── common.resource                  # Shared keywords + library imports
│   ├── api_keywords.resource            # Domain-specific CRUD keywords
│   └── bdd_keywords.resource            # BDD step definitions
├── tests/
│   ├── __init__.robot                   # Suite init (logs env config)
│   ├── 01_basic_get_tests.robot         # GET requests, filtering
│   ├── 02_post_tests.robot              # POST requests, creation
│   ├── 03_put_patch_delete_tests.robot  # PUT, PATCH, DELETE
│   ├── 04_authentication_tests.robot    # Auth patterns, tokens
│   ├── 05_data_driven_tests.robot       # Templates, loops
│   ├── 06_advanced_tests.robot          # Chaining, JSONPath, schema
│   └── bdd/
│       ├── __init__.robot               # BDD suite init
│       ├── 01_posts_retrieval.robot     # Feature: Posts Retrieval
│       ├── 02_posts_creation.robot      # Feature: Posts Creation
│       ├── 03_posts_update_delete.robot # Feature: Update & Deletion
│       ├── 04_users_and_comments.robot  # Feature: Users & Comments
│       └── 05_e2e_crud_lifecycle.robot  # Feature: E2E CRUD Lifecycle
├── utils/
│   └── run_tests.py                     # CLI test runner script
├── results/                             # Auto-generated test output
├── requirements.txt                     # Python dependencies
├── pyproject.toml                       # Project metadata & tooling
├── .gitignore                           # Git ignore rules
├── .env.example                         # Environment variable template
├── study_guide.md                       # Study guide
└── interview_questions.md               # Interview prep
```

---

## 🚀 Quick Setup

### 1. Install Python (3.8+)
```bash
python --version
```

### 2. Create Virtual Environment (Recommended)
```bash
python -m venv venv
venv\Scripts\activate        # Windows
# source venv/bin/activate   # Mac/Linux
```

### 3. Install Dependencies
```bash
pip install -r requirements.txt
```

### 4. Configure Environment
```bash
# Copy and edit the environment template
copy .env.example .env

# Or set the environment via command line
set ENV=dev                  # Windows
# export ENV=dev             # Mac/Linux
```

### 5. Verify Installation
```bash
robot --version
```

---

## ▶️ Running Tests

### Run All Tests (90 tests)
```bash
robot --variable ENV:dev --outputdir results tests/
```

### Run With Custom Listener (JSON reports)
```bash
robot --variable ENV:dev --outputdir results --listener listeners/custom_listener.py tests/
```

### Use the Test Runner Script
```bash
# Run all tests (dev environment)
python utils/run_tests.py

# Run against staging
python utils/run_tests.py --env staging

# Run only smoke tests
python utils/run_tests.py --tags smoke

# Run BDD tests only
python utils/run_tests.py --suite bdd

# Production smoke tests (destructive tests auto-skipped)
python utils/run_tests.py --env prod --tags smoke

# Dry run (syntax validation only)
python utils/run_tests.py --dryrun
```

### Run by Environment
```bash
# Development (verbose, all tests)
robot --variable ENV:dev --outputdir results/dev tests/

# Staging (standard tests)
robot --variable ENV:staging --outputdir results/staging tests/

# Production (read-only smoke tests)
robot --variable ENV:prod --outputdir results/prod --include smoke tests/
```

### Run BDD Tests Only (28 tests)
```bash
robot --variable ENV:dev --outputdir results/bdd tests/bdd/
```

### Run by Tag
```bash
# Smoke tests
robot --outputdir results --include smoke tests/

# BDD tests
robot --outputdir results --include bdd tests/

# Exclude slow tests
robot --outputdir results --exclude performance tests/
```

### Run a Specific Suite
```bash
robot --outputdir results tests/01_basic_get_tests.robot
```

### Run a Single Test Case
```bash
robot --outputdir results --test "Get List Of All Posts" tests/01_basic_get_tests.robot
```

---

## 🏗️ Architecture

### Layer Diagram

```
┌──────────────────────────────────────────────────────┐
│                   TEST SUITES                        │
│  tests/*.robot  │  tests/bdd/*.robot                 │
├──────────────────────────────────────────────────────┤
│                 RESOURCE LAYER                       │
│  common.resource │ api_keywords.resource             │
│  bdd_keywords.resource                               │
├──────────────────────────────────────────────────────┤
│              PYTHON LIBRARIES                        │
│  api_client │ data_generator │ json_validator        │
│  response_handler │ retry_handler                    │
├──────────────────────────────────────────────────────┤
│             CONFIGURATION                            │
│  config_manager.py │ variables.py                    │
│  environments/*.yaml                                 │
├──────────────────────────────────────────────────────┤
│           DATA & SCHEMAS                             │
│  data/schemas/*.json │ data/test_payloads/*.json     │
├──────────────────────────────────────────────────────┤
│          INFRASTRUCTURE                              │
│  listeners/ │ utils/ │ .github/workflows/            │
└──────────────────────────────────────────────────────┘
```

### Config System Flow

```
robot --variable ENV:staging tests/
        │
        ▼
  variables.py reads ENV
        │
        ▼
  Loads config/environments/staging.yaml
        │
        ▼
  Populates BASE_URL, TIMEOUT, RETRY, etc.
        │
        ▼
  common.resource uses the variables
        │
        ▼
  Tests execute against staging environment
```

---

## ⚙️ Environment Configuration

The framework uses **YAML-based configuration** per environment:

| Environment | File | Use Case |
|-------------|------|----------|
| `dev` | `config/environments/dev.yaml` | Daily development, verbose logging |
| `staging` | `config/environments/staging.yaml` | Pre-release validation |
| `prod` | `config/environments/prod.yaml` | Read-only smoke tests, strict guards |
| `local` | `config/environments/local.yaml` | Local dev, max verbosity |

### Config Fields

| Section | Key | Description |
|---------|-----|-------------|
| `api` | `base_url` | Target API URL |
| `api` | `timeout` | Request timeout (seconds) |
| `api` | `retry_count` | Max retries on failure |
| `auth` | `token_prefix` | Auth header prefix (Bearer) |
| `logging` | `level` | Log verbosity |
| `safety` | `allow_destructive_tests` | Guard for POST/PUT/DELETE |

### Override via Environment Variables

```bash
# Override base URL
set API_BASE_URL=https://my-api.example.com

# Override environment
set ENV=staging
```

---

## 🐍 Custom Python Libraries

All Python libraries are auto-imported in `common.resource` and available in every test:

### `libraries/data_generator.py` — Test Data Factory

```robotframework
# Generate unique post payload
${post}=    Generate Post Payload    user_id=3
${posts}=   Generate Multiple Posts  count=10

# Generate unique user
${user}=    Generate User Payload

# Generate random strings
${str}=     Generate Random String   length=20
${id}=      Generate UUID
```

### `libraries/json_validator.py` — Schema Validation

```robotframework
# Validate response against schema file (data/schemas/post_schema.json)
Validate Against Schema    ${response.json()}    post

# Validate every item in a list
Validate List Against Schema    ${posts}    post

# Check field existence
Validate Response Fields Exist    ${json}    id    title    body

# Check field types
Validate Field Types    ${json}    id=int    title=str    userId=int
```

### `libraries/response_handler.py` — Response Utilities

```robotframework
# Extract nested field
${city}=    Extract Field From Response    ${json}    address.city

# Extract field from every item
${titles}=  Extract Fields From List    ${posts}    title

# Filter list
${user1}=   Filter List By Field    ${posts}    userId    1

# Compare two responses
${diff}=    Compare Responses    ${before}    ${after}
```

### `libraries/api_client.py` — Custom HTTP Client

```robotframework
Library    ../libraries/api_client.py

Set Auth Token    my_jwt_token
${resp}=    API GET     /posts/1
${resp}=    API POST    /posts    body=${payload}
${time}=    Get Response Time Ms    ${resp}
```

### `libraries/retry_handler.py` — Retry Logic

```robotframework
# Retry until expected status
${resp}=    Retry GET Until Status    api    /posts/1    200    max_retries=5

# Wait for API to be available (CI/CD startup)
Wait For API Availability    https://api.example.com
```

---

## 🧪 BDD Framework

Uses **Robot Framework's native Given/When/Then** support:

```robotframework
*** Test Cases ***
Retrieve All Posts From The API
    Given there are posts in the system
    When I request all posts
    Then the response status code should be 200
    And the response should contain 100 items
    And each post should have a valid structure
```

| Feature File | Scenarios | Description |
|-------------|-----------|-------------|
| `01_posts_retrieval.robot` | 6 | GET posts, filtering, headers |
| `02_posts_creation.robot` | 5 | POST creation, edge cases |
| `03_posts_update_delete.robot` | 7 | PUT, PATCH, DELETE |
| `04_users_and_comments.robot` | 5 | Users, comments, nested JSON |
| `05_e2e_crud_lifecycle.robot` | 5 | Full CRUD lifecycle |

---

## 📊 Test Reports

### Standard Reports
| File | Description |
|------|-------------|
| `results/report.html` | High-level pass/fail summary |
| `results/log.html` | Detailed execution log |
| `results/output.xml` | Machine-readable XML for CI/CD |

### Custom Listener Reports
| File | Description |
|------|-------------|
| `results/execution_summary.json` | JSON summary with timing, pass rate, slowest tests |
| `results/failed_tests.txt` | Failed test names for re-run |

---

## 🏷️ Test Tags Reference

| Tag | Description | Count |
|-----|-------------|-------|
| `smoke` | Critical path tests | 16 |
| `get` | GET request tests | 22 |
| `post` | POST/create tests | 13 |
| `put` | PUT (full update) | 7 |
| `patch` | PATCH (partial update) | 9 |
| `delete` | DELETE tests | 5 |
| `auth` | Authentication patterns | 9 |
| `negative` | Error scenarios | 2 |
| `data-driven` | Template/loop tests | 14 |
| `advanced` | Advanced concepts | 16 |
| `e2e` | End-to-end flows | 6 |
| `bdd` | BDD Given/When/Then | 28 |
| `educational` | Concept demos | 5 |
| `performance` | Response timing | 3 |

---

## 🔄 CI/CD Pipeline

GitHub Actions workflow (`.github/workflows/api_tests.yml`):

| Job | Description |
|-----|-------------|
| `validate` | Dry-run syntax check |
| `api-tests` | Matrix strategy: dev + staging |
| `bdd-tests` | BDD feature tests |
| `manual-run` | Workflow dispatch with env/tag inputs |

### Trigger Manually

```bash
# Via GitHub CLI
gh workflow run api_tests.yml -f environment=staging -f test_tags=smoke
```

---

## 🔗 API Under Test

| API | URL | Description |
|-----|-----|-------------|
| JSONPlaceholder | https://jsonplaceholder.typicode.com | Free REST API |

### Endpoints
| Endpoint | Records | Description |
|----------|---------|-------------|
| `/posts` | 100 | Blog posts |
| `/users` | 10 | Users with nested data |
| `/comments` | 500 | Post comments |
| `/albums` | 100 | Photo albums |
| `/todos` | 200 | Todo items |

---

## 💡 Key Concepts

| # | Concept | Location |
|---|---------|----------|
| 1 | **Environment Config** | `config/environments/*.yaml` |
| 2 | **Python-RF Integration** | `libraries/*.py` |
| 3 | **BDD / Gherkin Syntax** | `tests/bdd/*.robot` |
| 4 | **Custom Listener** | `listeners/custom_listener.py` |
| 5 | **JSON Schema Validation** | `data/schemas/*.json` |
| 6 | **Data Generation** | `libraries/data_generator.py` |
| 7 | **Retry with Backoff** | `libraries/retry_handler.py` |
| 8 | **CI/CD Pipeline** | `.github/workflows/api_tests.yml` |
| 9 | **Session Management** | `resources/common.resource` |
| 10 | **Data-Driven Testing** | `tests/05_data_driven_tests.robot` |
| 11 | **Response Chaining** | `tests/06_advanced_tests.robot` |
| 12 | **Auth Patterns** | `tests/04_authentication_tests.robot` |

---

## 📚 Study Materials

- **`study_guide.md`** — Complete Robot Framework API testing guide (15 topics)
- **`interview_questions.md`** — 50+ interview questions with answers

---

## ✅ Test Results

```
==============================================================================
Tests                                                                 | PASS |
90 tests, 90 passed, 0 failed (62 standard + 28 BDD)
==============================================================================

============================================================
  EXECUTION SUMMARY
============================================================
  Environment : dev
  Total Tests : 90
  Passed      : 90
  Failed      : 0
  Skipped     : 0
  Pass Rate   : 100.0%
============================================================
```
