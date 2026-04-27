# 🏗️ Project Architecture — Enterprise Robot Framework API Testing

---

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                        EXECUTION LAYER                              │
│                                                                     │
│   CLI Runner              CI/CD Pipeline           Manual Run       │
│   utils/run_tests.py      .github/workflows/       robot --variable │
│   --env staging            api_tests.yml            ENV:dev tests/  │
│   --tags smoke                                                      │
└────────────────────────────────┬────────────────────────────────────┘
                                 │
                                 ▼
┌─────────────────────────────────────────────────────────────────────┐
│                         TEST LAYER                                  │
│                                                                     │
│  ┌──────────────────────┐     ┌──────────────────────────────┐     │
│  │  Standard Tests      │     │  BDD Feature Tests           │     │
│  │  tests/*.robot       │     │  tests/bdd/*.robot           │     │
│  │                      │     │                              │     │
│  │  01_basic_get        │     │  01_posts_retrieval          │     │
│  │  02_post             │     │  02_posts_creation           │     │
│  │  03_put_patch_delete │     │  03_posts_update_delete      │     │
│  │  04_authentication   │     │  04_users_and_comments       │     │
│  │  05_data_driven      │     │  05_e2e_crud_lifecycle       │     │
│  │  06_advanced         │     │                              │     │
│  └──────────┬───────────┘     └──────────────┬───────────────┘     │
│             │                                │                      │
│             │   ┌────────────────────────┐    │                      │
│             └──►│  __init__.robot        │◄───┘                      │
│                 │  (Suite Setup:         │                           │
│                 │   Logs ENV config)     │                           │
│                 └────────────────────────┘                           │
└────────────────────────────────┬────────────────────────────────────┘
                                 │
                                 ▼
┌─────────────────────────────────────────────────────────────────────┐
│                       RESOURCE LAYER                                │
│                                                                     │
│  ┌─────────────────┐  ┌──────────────────┐  ┌──────────────────┐   │
│  │ common.resource  │  │ api_keywords     │  │ bdd_keywords     │   │
│  │                  │  │ .resource        │  │ .resource        │   │
│  │ • Session mgmt   │  │                  │  │                  │   │
│  │ • Library imports │◄─┤ • Get Single Post│  │ • Given steps    │   │
│  │ • Assertions     │  │ • Create New Post│  │ • When steps     │   │
│  │ • Env keywords   │  │ • Update Post    │  │ • Then steps     │   │
│  │                  │  │ • Delete Post    │  │ • Shared state   │   │
│  └────────┬─────────┘  └─────────┬────────┘  └────────┬─────────┘   │
│           │                      │                     │            │
└───────────┼──────────────────────┼─────────────────────┼────────────┘
            │                      │                     │
            ▼                      ▼                     ▼
┌─────────────────────────────────────────────────────────────────────┐
│                     PYTHON LIBRARIES LAYER                          │
│                                                                     │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐                │
│  │ api_client   │ │data_generator│ │json_validator │                │
│  │              │ │              │ │              │                │
│  │ • API GET    │ │ • Generate   │ │ • Validate   │                │
│  │ • API POST   │ │   Post/User  │ │   Against    │                │
│  │ • Set Auth   │ │ • Random     │ │   Schema     │                │
│  │ • Log Req    │ │   Strings    │ │ • Field Types│                │
│  └──────────────┘ └──────────────┘ └──────────────┘                │
│                                                                     │
│  ┌──────────────┐ ┌──────────────┐                                 │
│  │response_     │ │retry_handler │                                 │
│  │handler       │ │              │                                 │
│  │              │ │ • Retry GET  │                                 │
│  │ • Extract    │ │ • Exponential│                                 │
│  │ • Filter     │ │   Backoff    │                                 │
│  │ • Compare    │ │ • Wait API   │                                 │
│  └──────────────┘ └──────────────┘                                 │
└────────────────────────────────┬────────────────────────────────────┘
                                 │
                                 ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    CONFIGURATION LAYER                               │
│                                                                     │
│  ┌──────────────────────┐    ┌──────────────────────────────┐      │
│  │  variables.py        │    │  config/config_manager.py    │      │
│  │                      │    │                              │      │
│  │  • Reads ENV var     │───►│  • Loads YAML configs        │      │
│  │  • Loads YAML config │    │  • Dot-notation access       │      │
│  │  • Sets BASE_URL     │    │  • RF keyword interface      │      │
│  │  • Sets TIMEOUT      │    │  • Environment switching     │      │
│  │  • Fallback defaults │    │                              │      │
│  └──────────────────────┘    └──────────────┬───────────────┘      │
│                                             │                       │
│         ┌───────────────────────────────────┼──────────────┐        │
│         │                                   │              │        │
│         ▼                ▼                  ▼              ▼        │
│  ┌────────────┐  ┌────────────┐  ┌────────────┐  ┌────────────┐   │
│  │  dev.yaml  │  │staging.yaml│  │ prod.yaml  │  │ local.yaml │   │
│  │            │  │            │  │            │  │            │   │
│  │ timeout:30 │  │ timeout:20 │  │ timeout:15 │  │ timeout:60 │   │
│  │ debug:true │  │ debug:false│  │ debug:false│  │ debug:true │   │
│  │ log:DEBUG  │  │ log:INFO   │  │ log:WARN   │  │ log:TRACE  │   │
│  │ retry:3    │  │ retry:2    │  │ retry:1    │  │ retry:5    │   │
│  └────────────┘  └────────────┘  └────────────┘  └────────────┘   │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                       DATA LAYER                                    │
│                                                                     │
│  ┌──────────────────────┐    ┌──────────────────────────────┐      │
│  │  data/schemas/       │    │  data/test_payloads/         │      │
│  │                      │    │                              │      │
│  │  • post_schema.json  │    │  • posts.json (valid/edge)   │      │
│  │  • user_schema.json  │    │  • users.json (known data)   │      │
│  │  • comment_schema.json│   │                              │      │
│  │                      │    │  Used by json_validator.py   │      │
│  │  Used by             │    │  and test suites             │      │
│  │  json_validator.py   │    │                              │      │
│  └──────────────────────┘    └──────────────────────────────┘      │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                  REPORTING & INFRA LAYER                             │
│                                                                     │
│  ┌─────────────────┐  ┌─────────────────┐  ┌──────────────────┐   │
│  │ Custom Listener  │  │ RF Reports      │  │ CI/CD Pipeline   │   │
│  │                  │  │                 │  │                  │   │
│  │ • execution_     │  │ • report.html   │  │ • Validate job   │   │
│  │   summary.json   │  │ • log.html      │  │ • Matrix tests   │   │
│  │ • failed_tests   │  │ • output.xml    │  │ • BDD tests      │   │
│  │   .txt           │  │                 │  │ • Manual dispatch│   │
│  │ • Pass rate      │  │                 │  │ • Artifact upload│   │
│  │ • Slowest tests  │  │                 │  │                  │   │
│  └─────────────────┘  └─────────────────┘  └──────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Request Flow — What Happens When a Test Runs

```
1. robot --variable ENV:staging --include smoke tests/

2. tests/__init__.robot
   └── Suite Setup: Log Suite Configuration
       └── Reads ${ENV}, ${BASE_URL}, ${REQUEST_TIMEOUT}

3. variables.py loads
   └── Detects ENV=staging
   └── Opens config/environments/staging.yaml
   └── Sets: BASE_URL, REQUEST_TIMEOUT, RETRY_COUNT, etc.

4. common.resource imports
   ├── RequestsLibrary, Collections, JSONLibrary
   ├── libraries/data_generator.py
   ├── libraries/json_validator.py
   ├── libraries/response_handler.py
   └── libraries/retry_handler.py

5. Test Suite Starts
   └── Suite Setup: Create API Session
       └── Creates HTTP session to BASE_URL with COMMON_HEADERS

6. Test Case Executes (e.g., "Get List Of All Posts")
   ├── Calls keyword: Get All Posts (from api_keywords.resource)
   │   └── GET On Session  api  /posts
   ├── Calls keyword: Verify Response Status  ${response}  200
   └── Validates: count == 100

7. Suite Teardown: Delete All Sessions

8. Listener generates execution_summary.json
```

---

## BDD Flow — How Given/When/Then Works

```
Test File (tests/bdd/01_posts_retrieval.robot):
┌────────────────────────────────────────────┐
│  Given there are posts in the system       │
│  When I request all posts                  │
│  Then the response status code should be 200│
│  And the response should contain 100 items │
└──────────────────┬─────────────────────────┘
                   │
                   │  RF strips Given/When/Then/And prefix
                   ▼
Step Definitions (resources/bdd_keywords.resource):
┌────────────────────────────────────────────┐
│  there are posts in the system             │─── Calls: Get All Posts
│  I request all posts                       │─── Calls: Get All Posts → ${RESPONSE}
│  the response status code should be ${s}   │─── Calls: Verify Response Status
│  the response should contain ${n} items    │─── Calls: Get Length + Assert
└──────────────────┬─────────────────────────┘
                   │
                   ▼
API Keywords (resources/api_keywords.resource):
┌────────────────────────────────────────────┐
│  Get All Posts                             │
│    ${response}= GET On Session api /posts  │
│    RETURN ${response}                      │
└────────────────────────────────────────────┘
```

---

## Config Switching — Environment Flow

```
                    ┌─────────────────┐
                    │  robot command   │
                    │  --variable      │
                    │  ENV:staging     │
                    └────────┬────────┘
                             │
                             ▼
                    ┌─────────────────┐
                    │  variables.py   │
                    │  ENV = "staging"│
                    └────────┬────────┘
                             │
                             ▼
              ┌──────────────────────────┐
              │  config/environments/    │
              │  staging.yaml            │
              │                          │
              │  api:                    │
              │    base_url: https://... │
              │    timeout: 20           │
              │    retry_count: 2        │
              │  logging:                │
              │    level: INFO           │
              └──────────┬───────────────┘
                         │
              ┌──────────┴───────────────┐
              │                          │
              ▼                          ▼
    ┌─────────────────┐      ┌─────────────────┐
    │  BASE_URL =     │      │  common.resource │
    │  "https://..."  │      │  Create Session  │
    │  TIMEOUT = 20   │      │  with staged     │
    │  RETRY = 2      │      │  values          │
    └─────────────────┘      └─────────────────┘
```

---

## Python Library Integration — How .py Becomes RF Keywords

```
libraries/data_generator.py                    Robot Framework Test
┌─────────────────────────────┐    ┌──────────────────────────────────┐
│ class DataGenerator:        │    │ *** Settings ***                 │
│   ROBOT_LIBRARY_SCOPE =     │    │ Library  ../libraries/           │
│     "GLOBAL"                │    │          data_generator.py       │
│                             │    │                                  │
│   @keyword("Generate Post   │◄──│ *** Test Cases ***               │
│     Payload")               │    │ My Test                         │
│   def generate_post(self,   │    │   ${post}= Generate Post Payload│
│     user_id=1, title=None): │    │   ...    user_id=5              │
│     return {                │    │   Log  ${post}[title]           │
│       "title": title or     │    │                                  │
│         f"Test Post {uid}", │    │                                  │
│       "body": ...,          │    │                                  │
│       "userId": user_id     │    │                                  │
│     }                       │    │                                  │
└─────────────────────────────┘    └──────────────────────────────────┘

Key Rules:
  • Class name = Library name (or use module-level functions)
  • ROBOT_LIBRARY_SCOPE controls instance lifetime (GLOBAL/SUITE/TEST)
  • @keyword decorator maps Python method → RF keyword name
  • Method args become RF keyword arguments
  • Return value becomes RF variable assignment
```

---

## File Dependency Map

```
tests/01_basic_get_tests.robot
  ├── imports: resources/common.resource
  │     ├── imports: RequestsLibrary, Collections, JSONLibrary
  │     ├── imports: libraries/data_generator.py
  │     ├── imports: libraries/json_validator.py
  │     ├── imports: libraries/response_handler.py
  │     ├── imports: libraries/retry_handler.py
  │     └── imports: resources/variables.py
  │           └── reads: config/environments/${ENV}.yaml
  │
  └── imports: resources/api_keywords.resource
        └── imports: resources/common.resource (shared)

tests/bdd/01_posts_retrieval.robot
  └── imports: resources/bdd_keywords.resource
        ├── imports: resources/common.resource
        └── imports: resources/api_keywords.resource
```

---

## Directory Purpose Map

| Directory | Purpose | Key Pattern |
|-----------|---------|-------------|
| `config/` | Environment-specific YAML configs | Strategy Pattern |
| `config/environments/` | Per-env settings (dev/staging/prod) | Configuration Profile |
| `libraries/` | Custom Python → RF keyword libraries | Adapter Pattern |
| `data/schemas/` | JSON Schema contracts for validation | Contract Testing |
| `data/test_payloads/` | Static test fixtures | Test Data Management |
| `listeners/` | Execution hooks for custom reporting | Observer Pattern |
| `resources/` | RF keyword files + variable loader | Page Object (API) |
| `tests/` | Standard Robot test suites | Test Suite Pattern |
| `tests/bdd/` | Given/When/Then feature tests | BDD/Gherkin Pattern |
| `utils/` | CLI runner scripts | Command Pattern |
| `.github/workflows/` | CI/CD automation | Pipeline as Code |
| `results/` | Auto-generated RF output | — |

---

## Design Patterns Used

| Pattern | Where | Why |
|---------|-------|-----|
| **Keyword Abstraction** | `api_keywords.resource` | Reusable CRUD operations hide HTTP details |
| **Config Profile** | `config/environments/*.yaml` | Same tests, different environments |
| **Factory** | `libraries/data_generator.py` | Generate unique test data per run |
| **Contract Testing** | `data/schemas/*.json` | Validate API response structure |
| **Observer** | `listeners/custom_listener.py` | Hook into test events for reporting |
| **BDD Step Mapping** | `bdd_keywords.resource` | Natural language → API operations |
| **Suite Variable State** | BDD `${RESPONSE}` | Chain Given → When → Then |
| **Retry with Backoff** | `libraries/retry_handler.py` | Handle flaky API calls |
