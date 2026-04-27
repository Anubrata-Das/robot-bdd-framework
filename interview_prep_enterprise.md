# 🎯 Interview Prep — Robot Framework Enterprise API Testing

> **60+ questions** focused on enterprise-level concepts.
> Each answer references YOUR actual project code.
> Organized by topic — start with Section 1 (most likely to be asked).

---

## 📋 Table of Contents

1. [Project Walkthrough (Q1–Q8)](#1-project-walkthrough) ⭐ **Start here**
2. [BDD Framework (Q9–Q16)](#2-bdd-framework)
3. [Python Integration (Q17–Q25)](#3-python-integration)
4. [Config Management (Q26–Q32)](#4-config-management)
5. [Schema Validation (Q33–Q37)](#5-schema-validation)
6. [CI/CD & Listeners (Q38–Q44)](#6-cicd--listeners)
7. [Error Handling & Retry (Q45–Q50)](#7-error-handling--retry)
8. [Scenario-Based Questions (Q51–Q60)](#8-scenario-based-questions)
9. [Quick Fire Round (Q61–Q70)](#9-quick-fire-round)

---

## 1. Project Walkthrough

### Q1: Walk me through your project architecture.

**Answer:**
> "Our project follows an enterprise-level layered architecture with clear separation of concerns:
>
> **Test Layer** → Contains 62 standard tests and 28 BDD tests across 11 `.robot` files.
>
> **Resource Layer** → `common.resource` imports all libraries and defines shared keywords. `api_keywords.resource` has domain-specific CRUD operations. `bdd_keywords.resource` maps Given/When/Then steps.
>
> **Python Libraries Layer** → 5 custom Python libraries: `api_client.py` for HTTP with auth management, `data_generator.py` for dynamic test data, `json_validator.py` for schema validation, `response_handler.py` for extraction/filtering, and `retry_handler.py` for resilient API calls.
>
> **Config Layer** → YAML-based environment configs (dev/staging/prod/local) loaded via `variables.py`. Switch environments with `--variable ENV:staging`.
>
> **Data Layer** → JSON schemas for contract testing and static test payloads.
>
> **Infrastructure** → Custom listener for JSON reports, GitHub Actions CI/CD, CLI test runner."

---

### Q2: How many tests do you have and how are they organized?

**Answer:**
> "90 total tests: 62 standard + 28 BDD.
>
> Standard tests are split across 6 suites by HTTP method/concept:
> - Suite 01: Basic GET (11 tests)
> - Suite 02: POST creation (8 tests)
> - Suite 03: PUT, PATCH, DELETE (9 tests)
> - Suite 04: Authentication patterns (9 tests)
> - Suite 05: Data-driven tests (14 tests)
> - Suite 06: Advanced — chaining, JSONPath, schema (11 tests)
>
> BDD tests are 5 feature files in `tests/bdd/`:
> - Posts retrieval, creation, update/delete, users/comments, E2E CRUD lifecycle"

---

### Q3: How do you run tests for different environments?

**Answer:**
```bash
# Development (default)
robot --variable ENV:dev tests/

# Staging
robot --variable ENV:staging tests/

# Production (read-only, smoke only)
robot --variable ENV:prod --include smoke tests/

# Or using the CLI runner
python utils/run_tests.py --env staging --tags smoke
```

> "`variables.py` reads the `ENV` variable, loads the matching YAML config from `config/environments/`, and populates variables like `BASE_URL`, `REQUEST_TIMEOUT`, `RETRY_COUNT`. Tests don't need to change — only the config changes per environment."

---

### Q4: Explain the difference between a Resource file and a Library in your project.

**Answer:**

| | Resource File | Python Library |
|---|---|---|
| **Language** | Robot Framework syntax | Python |
| **Extension** | `.resource` | `.py` |
| **Contains** | RF keywords, variables, imports | Python classes/functions as keywords |
| **Import** | `Resource ../resources/common.resource` | `Library ../libraries/api_client.py` |
| **In our project** | `common.resource`, `api_keywords.resource`, `bdd_keywords.resource` | `api_client.py`, `data_generator.py`, `json_validator.py`, etc. |
| **Best for** | Orchestrating keywords, business logic | Complex logic, data processing, external integrations |

> "We use Resources for keyword composition and business logic, and Python Libraries for anything that needs loops, string manipulation, file I/O, or external package integration."

---

### Q5: What is your test execution flow?

**Answer:**
> "When we run `robot --variable ENV:staging tests/`:
> 1. `tests/__init__.robot` runs Suite Setup → logs environment info
> 2. `variables.py` detects `ENV=staging`, loads `config/environments/staging.yaml`
> 3. `common.resource` imports all libraries (RequestsLibrary, our custom Python libs)
> 4. Each test suite's `Suite Setup` calls `Create API Session` with the configured `BASE_URL`
> 5. Test cases execute using keywords from `api_keywords.resource`
> 6. `Suite Teardown` calls `Delete All Sessions`
> 7. Custom listener writes `execution_summary.json`
> 8. Robot Framework generates `report.html`, `log.html`, `output.xml`"

---

### Q6: How do you handle test data?

**Answer:**
> "Three approaches:
>
> **1. Dynamic generation** — `data_generator.py` creates unique payloads per test run using UUIDs and timestamps. This prevents test pollution.
> ```robot
> ${post}=    Generate Post Payload    user_id=3
> # Returns: {title: "Test Post a1b2c3d4", body: "...", userId: 3}
> ```
>
> **2. Static fixtures** — `data/test_payloads/posts.json` and `users.json` for repeatable edge cases.
>
> **3. Inline data** — For simple cases, we use `Create Dictionary` directly in tests.
>
> **4. Data-driven from templates** — Suite 05 uses `[Template]` keyword with different data rows."

---

### Q7: How do you manage session and state across tests?

**Answer:**
> "We use a `Suite Setup` / `Suite Teardown` pattern:
> ```robot
> Suite Setup       Create API Session    # Creates a session named 'api'
> Suite Teardown    Delete All Sessions   # Cleans up connections
> ```
>
> The session is a **connection pool** to the base URL. All tests in the suite reuse it, which is significantly faster than creating a session per test.
>
> For **state sharing**, we use `Set Suite Variable` — for example, in BDD tests, `${RESPONSE}` is shared across Given/When/Then steps via suite variables."

---

### Q8: What reporting mechanisms do you have?

**Answer:**
> "Three levels:
>
> **1. Robot Framework built-in**: `report.html` (summary), `log.html` (detailed), `output.xml` (CI/CD integration)
>
> **2. Custom listener**: Generates `execution_summary.json` with pass rate, duration, slowest tests, per-suite stats, and `failed_tests.txt` for selective re-runs.
>
> **3. CI/CD artifacts**: GitHub Actions uploads reports as downloadable artifacts with 30-day retention."

---

## 2. BDD Framework

### Q9: How does BDD work in Robot Framework?

**Answer:**
> "Robot Framework has **native BDD support**. It automatically strips `Given`, `When`, `Then`, `And`, `But` prefixes from keyword names during matching.
>
> So when I write:
> ```robot
> Given the API is available
> When I request all posts
> Then the response status code should be 200
> ```
>
> RF matches these to keywords named:
> ```robot
> the API is available
> I request all posts
> the response status code should be ${expected_status}
> ```
>
> **No extra library or plugin** is needed — it's built into RF core."

---

### Q10: How do you chain state between Given/When/Then steps?

**Answer:**
> "We use `Set Suite Variable` to share state:
> ```robot
> *** Variables ***
> ${RESPONSE}              ${EMPTY}
> ${CREATED_RESOURCE_ID}   ${EMPTY}
>
> *** Keywords ***
> I request all posts
>     ${response}=    Get All Posts
>     Set Suite Variable    ${RESPONSE}    ${response}
>
> the response status code should be ${expected_status}
>     Verify Response Status    ${RESPONSE}    ${expected_status}
> ```
>
> The `When` step stores the response, and the `Then` step reads it. This is the same pattern used in Cucumber's World object."

---

### Q11: What's the difference between BDD tests and regular tests in your project?

**Answer:**

| Aspect | Standard Tests | BDD Tests |
|--------|---------------|-----------|
| **Location** | `tests/*.robot` | `tests/bdd/*.robot` |
| **Style** | Technical keyword calls | Given/When/Then natural language |
| **Audience** | Developers, testers | Business stakeholders, POs |
| **Keywords** | `api_keywords.resource` directly | `bdd_keywords.resource` → wraps api_keywords |
| **State** | Local variables | Suite variables (`${RESPONSE}`) |
| **Tag** | Various | All tagged `bdd` |

> "Both test the same APIs; BDD adds a human-readable abstraction layer. We can run BDD tests separately with `--include bdd` or `--suite bdd`."

---

### Q12: How do you write a BDD feature file in Robot Framework?

**Answer:**
```robot
*** Settings ***
Documentation     Feature: Posts Retrieval
...               As an API consumer
...               I want to retrieve posts from the API
...               So that I can display content

Resource          ../../resources/bdd_keywords.resource

Suite Setup       Given the API is available
Suite Teardown    Delete All Sessions

*** Test Cases ***
Retrieve All Posts From The API
    [Tags]    bdd    smoke    get
    Given there are posts in the system
    When I request all posts
    Then the response status code should be 200
    And the response should contain 100 items
    And each post should have a valid structure
```

> "The `Documentation` acts as the Feature description. Each test case is a Scenario. The `Suite Setup` with `Given` is the Background."

---

### Q13: Why did you choose RF's native BDD over Behave or pytest-bdd?

**Answer:**
> "Three reasons:
> 1. **No extra dependencies** — RF's Given/When/Then is built-in
> 2. **Single framework** — Don't need to maintain Gherkin `.feature` files separately from step definitions
> 3. **Unified reporting** — BDD and standard tests appear in the same RF report
>
> The tradeoff is that RF doesn't support Scenario Outlines or Feature-level tags the way Cucumber does, but RF's `[Template]` and `[Tags]` provide equivalent functionality."

---

### Q14: Can you have a Scenario Outline equivalent in RF BDD?

**Answer:**
> "Yes, using `[Template]`:
> ```robot
> *** Test Cases ***
> Create Post For User 1
>     [Template]    Create And Verify Post BDD
>     1    My Post    Post body    201
>
> Create Post For User 2
>     [Template]    Create And Verify Post BDD
>     2    Another Post    Another body    201
> ```
>
> Each template row is a separate test case in reports, equivalent to a Scenario Outline example row."

---

### Q15: How do you handle the Background section in RF BDD?

**Answer:**
> "Use `Suite Setup`:
> ```robot
> Suite Setup    Given the API is available
> ```
> This runs before every test file — equivalent to Cucumber's `Background` block."

---

### Q16: How are BDD step definitions organized?

**Answer:**
> "All in `resources/bdd_keywords.resource`, organized by prefix:
> - **GIVEN steps** — preconditions (`the API is available`, `a post exists with ID ${id}`)
> - **WHEN steps** — actions (`I request all posts`, `I create a new post...`)
> - **THEN steps** — assertions (`the response status code should be ${n}`, `the response should contain ${n} items`)
>
> Each step keyword delegates to `api_keywords.resource` so there's no code duplication."

---

## 3. Python Integration

### Q17: How do you integrate Python code with Robot Framework?

**Answer:**
> "Three ways:
>
> **1. Python Library** — A Python class with `ROBOT_LIBRARY_SCOPE` that exposes methods as RF keywords:
> ```python
> class DataGenerator:
>     ROBOT_LIBRARY_SCOPE = 'GLOBAL'
>
>     @keyword('Generate Post Payload')
>     def generate_post(self, user_id=1):
>         return {'title': f'Test {uuid4().hex[:8]}', 'userId': user_id}
> ```
>
> **2. Variables file** — A `.py` file imported with `Variables` keyword:
> ```robot
> Variables    variables.py    # All module-level variables become RF variables
> ```
>
> **3. Evaluate keyword** — Inline Python in tests:
> ```robot
> ${result}=    Evaluate    random.randint(1, 100)    modules=random
> ```"

---

### Q18: What is `ROBOT_LIBRARY_SCOPE` and what are the options?

**Answer:**

| Scope | Behavior | Use Case |
|-------|----------|----------|
| `TEST` | New instance per test case | Tests that need clean state |
| `SUITE` | New instance per test suite | Session management, suite-specific state |
| `GLOBAL` | Single instance for entire run | Configuration, caching, utilities |

> "In our project:
> - `DataGenerator` is `GLOBAL` — single instance creates unique data all run
> - `APIClient` is `SUITE` — each suite gets its own HTTP session
> - `JSONSchemaValidator` is `GLOBAL` — schemas are loaded once"

---

### Q19: How does the `@keyword` decorator work?

**Answer:**
```python
from robot.api.deco import keyword

class MyLibrary:
    @keyword("Generate Post Payload")    # RF keyword name
    def generate_post(self, user_id=1):  # Python method
        # Method args become keyword arguments
        return {"title": "Test", "userId": int(user_id)}
```

> "Without `@keyword`, the method name itself becomes the RF keyword (with underscores replaced by spaces). The decorator lets you customize the RF-visible name."

---

### Q20: What is the `@keyword` decorator's effect vs. not using it?

**Answer:**

| Without `@keyword` | With `@keyword` |
|---|---|
| Method `generate_post` → keyword `Generate Post` | `@keyword("Generate Post Payload")` → keyword `Generate Post Payload` |
| All public methods become keywords | Only decorated methods become keywords |
| No documentation metadata | Can add RF-specific doc |

---

### Q21: How do you pass complex data between Python libraries and RF tests?

**Answer:**
> "Python methods return native Python objects (dicts, lists, strings), and RF handles the conversion automatically:
> ```python
> def generate_user(self):
>     return {
>         'name': 'Alice',
>         'address': {'city': 'NYC', 'zip': '10001'}
>     }
> ```
> ```robot
> ${user}=    Generate User Payload
> Log    ${user}[name]              # Alice
> Log    ${user}[address][city]     # NYC
> ```
> Nested dicts, lists, and primitives all work seamlessly."

---

### Q22: How does your `variables.py` work with config loading?

**Answer:**
> "It's a **Python variables file** — every module-level variable becomes an RF variable:
> ```python
> import yaml, os
> from pathlib import Path
>
> ENV = os.environ.get('ENV', 'dev')
> _config_path = Path(__file__).parent.parent / 'config' / 'environments' / f'{ENV}.yaml'
>
> with open(_config_path) as f:
>     _config = yaml.safe_load(f)
>
> BASE_URL = _config['api']['base_url']       # Becomes ${BASE_URL}
> REQUEST_TIMEOUT = _config['api']['timeout']  # Becomes ${REQUEST_TIMEOUT}
> ```
>
> In RF: `Variables  variables.py` imports all module-level vars. Private vars with `_` prefix are excluded."

---

### Q23: How do you handle Python method arguments in RF keywords?

**Answer:**
```python
@keyword("Generate Post Payload")
def generate_post(self, user_id=1, title=None, body=None):
    ...
```
```robot
# Positional
${post}=    Generate Post Payload    5

# Named
${post}=    Generate Post Payload    user_id=5    title=Custom Title

# Default values work
${post}=    Generate Post Payload    # user_id defaults to 1
```

> "RF passes all arguments as strings. The Python method should convert types explicitly: `int(user_id)`. Default values should be Python types, not strings."

---

### Q24: What is `robot.api.logger` and why use it?

**Answer:**
```python
from robot.api import logger

logger.info("This appears in log.html", also_console=True)
logger.warn("Warning message")
logger.debug("Debug only visible at DEBUG log level")
```

> "Using `robot.api.logger` instead of `print()` ensures messages appear in the RF log.html with proper timestamps and levels. The `also_console=True` flag also prints to terminal."

---

### Q25: How do you make a Python class available in multiple resource files?

**Answer:**
> "Import it in `common.resource`, which is imported by all other resources:
> ```robot
> # common.resource
> Library    ../libraries/data_generator.py
> Library    ../libraries/json_validator.py
>
> # api_keywords.resource
> Resource    common.resource    # Inherits all library imports
> ```
> This ensures a single import chain with no duplication."

---

## 4. Config Management

### Q26: Why YAML for configuration instead of .env files or Python dicts?

**Answer:**
> "YAML supports **nested structures** (sections like `api`, `auth`, `logging`), is **human-readable**, and supports **comments**. Compared to:
> - `.env` files: flat key-value only, no nesting
> - Python dicts: need code changes to modify, not accessible to non-developers
> - JSON: doesn't support comments
>
> Our YAML configs also allow **type-safe values** (integers, booleans) without parsing."

---

### Q27: How does environment switching work at runtime?

**Answer:**
```bash
robot --variable ENV:staging tests/
```
> "The `--variable` flag passes `ENV=staging` to RF. Our `variables.py` reads it:
> ```python
> ENV = os.environ.get('ENV', 'dev')
> ```
> Then loads `config/environments/staging.yaml` and populates `BASE_URL`, `TIMEOUT`, etc.
>
> You can also set it as an environment variable: `export ENV=staging`"

---

### Q28: What safety guards does your prod config have?

**Answer:**
```yaml
# prod.yaml
safety:
  allow_destructive_tests: false
  skip_tags: ["destructive", "performance"]
  require_tags: ["smoke", "readonly"]
```
> "In production:
> - `ALLOW_DESTRUCTIVE` is `False` — used by `Skip If Production` keyword
> - Tests with destructive tags are excluded
> - Only smoke/readonly tests are allowed
> - SSL verification is enforced
> - Logging is minimal (no request/response body logging)"

---

### Q29: How do you override config values?

**Answer:**
> "Three levels, highest priority first:
> 1. **Environment variables**: `set API_BASE_URL=https://custom-api.com`
> 2. **RF command line**: `robot --variable BASE_URL:https://custom-api.com`
> 3. **YAML config**: `config/environments/dev.yaml`
>
> In `variables.py`:
> ```python
> BASE_URL = os.environ.get('API_BASE_URL', _config['api']['base_url'])
> ```"

---

### Q30: What happens if a config file is missing?

**Answer:**
> "`variables.py` has a try/except with fallback defaults:
> ```python
> try:
>     with open(_config_path) as f:
>         _config = yaml.safe_load(f)
> except:
>     _config = {}
>
> BASE_URL = _config.get('api', {}).get('base_url', 'https://jsonplaceholder...')
> ```
> Tests continue with sensible defaults rather than crashing."

---

### Q31: How is ConfigManager different from variables.py?

**Answer:**
> "`variables.py` is a **static loader** — it runs once at import time and sets module-level variables.
>
> `ConfigManager` is a **dynamic RF library** — it can be imported and queried at runtime:
> ```robot
> Library    ../config/config_manager.py    env=staging
>
> ${url}=    Get Config    api.base_url
> ${timeout}=    Get Timeout
> Log Config Summary
> ```
>
> Both exist because `variables.py` provides backward compatibility with all existing tests, while `ConfigManager` offers runtime flexibility."

---

### Q32: How do you handle secrets in different environments?

**Answer:**
> "**Never in YAML configs**. We use:
> 1. Environment variables: `export API_TOKEN=secret_token`
> 2. `.env.example` as a template (committed), `.env` for actual values (gitignored)
> 3. CI/CD secrets: GitHub Actions secrets injected as env vars
> 4. In `prod.yaml`, we use `${PROD_API_KEY}` as a placeholder indicating it must come from env."

---

## 5. Schema Validation

### Q33: What is JSON Schema validation and why is it important?

**Answer:**
> "JSON Schema defines the **contract** of an API response — what fields must exist, their types, and constraints. It's important because:
> - Catches **breaking changes** when backend modifies response structure
> - Validates **all fields** systematically, not just the ones you assert on
> - Acts as a **living specification** between frontend and backend teams"

---

### Q34: How does your schema validation work?

**Answer:**
> "`json_validator.py` loads schemas from `data/schemas/`:
> ```python
> # Loads post_schema.json, user_schema.json, comment_schema.json at init
> for schema_file in self._schema_dir.glob('*.json'):
>     self._schemas[schema_name] = json.load(f)
> ```
>
> Used in tests:
> ```robot
> Validate Against Schema    ${response.json()}    post
> Validate List Against Schema    ${posts}    post
> Validate Field Types    ${json}    id=int    title=str    userId=int
> ```"

---

### Q35: Show me a JSON Schema example from your project.

**Answer:**
```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "title": "Post",
  "type": "object",
  "required": ["id", "title", "body", "userId"],
  "properties": {
    "id":     {"type": "integer", "minimum": 1},
    "title":  {"type": "string", "minLength": 1},
    "body":   {"type": "string", "minLength": 1},
    "userId": {"type": "integer", "minimum": 1}
  },
  "additionalProperties": false
}
```

> "`required` ensures all 4 fields exist. `additionalProperties: false` catches unexpected fields. `minimum: 1` ensures IDs are positive."

---

### Q36: What's the difference between `Validate Against Schema` and `Validate Field Types`?

**Answer:**
> - `Validate Against Schema` uses a **full JSON Schema** from a file — validates structure, types, constraints, nested objects
> - `Validate Field Types` is a **quick inline check**: `id=int, title=str` — useful for ad-hoc validation without defining a full schema"

---

### Q37: How do you validate nested JSON objects like user addresses?

**Answer:**
```json
"address": {
  "type": "object",
  "required": ["street", "city", "zipcode", "geo"],
  "properties": {
    "geo": {
      "type": "object",
      "required": ["lat", "lng"]
    }
  }
}
```
> "JSON Schema supports nested `object` types with their own `required` and `properties` constraints. Our `user_schema.json` validates 3 levels: user → address → geo."

---

## 6. CI/CD & Listeners

### Q38: Describe your CI/CD pipeline.

**Answer:**
> "GitHub Actions with 4 jobs:
>
> 1. **validate** — Dry-run syntax check (`robot --dryrun`)
> 2. **api-tests** — Matrix strategy: runs against `dev` AND `staging` in parallel
> 3. **bdd-tests** — Runs all BDD feature tests
> 4. **manual-run** — `workflow_dispatch` with dropdown for environment and tag inputs
>
> All jobs upload test results as artifacts with 30-day retention."

---

### Q39: What is a matrix strategy and why use it?

**Answer:**
```yaml
strategy:
  fail-fast: false
  matrix:
    environment: [dev, staging]
```
> "It runs the same job multiple times with different parameters — in our case, against dev and staging simultaneously.
> `fail-fast: false` ensures both environments complete even if one fails.
> This catches environment-specific bugs."

---

### Q40: What is a Robot Framework Listener?

**Answer:**
> "A Listener is a **hook mechanism** that receives events during test execution: suite start/end, test start/end, keyword start/end.
>
> We use Listener API v3 (module-level functions):
> ```python
> ROBOT_LISTENER_API_VERSION = 3
>
> def start_test(data, result):
>     # Called before each test
>
> def end_test(data, result):
>     # Called after each test — we track pass/fail/timing
>
> def close():
>     # Called when execution ends — we write JSON report
> ```
>
> Invoked with: `robot --listener listeners/custom_listener.py tests/`"

---

### Q41: What does your custom listener produce?

**Answer:**
> "Two files:
> 1. **`execution_summary.json`** — Contains:
>    - Pass rate, total/passed/failed/skipped counts
>    - Duration in seconds
>    - Per-suite breakdown (each suite's pass/fail)
>    - Top 5 slowest tests (for performance monitoring)
>    - Environment name and timestamps
>
> 2. **`failed_tests.txt`** — List of failed test names for selective re-runs.
>
> Plus a console summary banner with pass rate."

---

### Q42: Difference between Listener API v2 and v3?

**Answer:**

| Aspect | v2 | v3 |
|--------|----|----|
| API | `ROBOT_LISTENER_API_VERSION = 2` | `= 3` |
| Arguments | Strings and attributes dict | RF model objects (`data`, `result`) |
| Method names | `start_test(name, attrs)` | `start_test(data, result)` |
| Access | Limited attribute access | Full model object access |

> "We use v3 because it provides rich model objects — `data.name`, `data.tags`, `result.status`, `result.message`."

---

### Q43: How do you re-run only failed tests?

**Answer:**
```bash
# Use RF's built-in rerun mechanism
robot --rerunfailed results/output.xml --outputdir results/rerun tests/

# Or use our failed_tests.txt from the listener
# (parse test names and pass via --test flag)
```

---

### Q44: How do you integrate with Jenkins/other CI tools?

**Answer:**
> "Robot Framework produces `output.xml` which is compatible with:
> - **Jenkins**: Robot Framework plugin parses output.xml
> - **GitLab CI**: Use `junit` format: `--xunit output_xunit.xml`
> - **Azure DevOps**: Upload test results task
>
> Our `execution_summary.json` can also be consumed by custom dashboards."

---

## 7. Error Handling & Retry

### Q45: How do you handle flaky API tests?

**Answer:**
> "Three strategies:
>
> 1. **Retry Handler library** — Retries with exponential backoff:
> ```robot
> ${resp}=    Retry GET Until Status    api    /posts/1    200    max_retries=3    backoff_factor=2.0
> ```
>
> 2. **RF built-in re-run** — `robot --rerunfailed output.xml`
>
> 3. **Wait for API availability** — In CI, wait for service startup:
> ```robot
> Wait For API Availability    https://api.example.com    max_wait_seconds=30
> ```"

---

### Q46: What is exponential backoff?

**Answer:**
> "Each retry waits longer than the previous:
> - Attempt 1: wait 1s
> - Attempt 2: wait 2s (1 × 2.0)
> - Attempt 3: wait 4s (2 × 2.0)
>
> This prevents overwhelming a recovering server. Our `retry_handler.py` implements this:
> ```python
> delay = float(delay_seconds)  # Initial: 1s
> for attempt in range(max_retries):
>     # ... try request ...
>     delay *= float(backoff_factor)  # 1 → 2 → 4 → 8
> ```"

---

### Q47: How do you handle TRY/EXCEPT in Robot Framework?

**Answer:**
```robot
TRY
    ${response}=    GET On Session    api    /posts/999
    Should Be Equal As Integers    ${response.status_code}    200
EXCEPT    AssertionError    AS    ${error}
    Log    Expected error: ${error}
FINALLY
    Log    Cleanup always runs
END
```

---

### Q48: How do you skip tests conditionally?

**Answer:**
```robot
Skip If Production
    IF    '${ENV}' == 'prod'
        Skip    Skipping destructive test in production
    END
```
> "We call `Skip If Production` in Suite Setup or individual tests. Skipped tests show as `SKIP` (not `FAIL`) in reports."

---

### Q49: What's the difference between `should_be_equal` vs `should_contain` vs `should_be_true`?

**Answer:**

| Keyword | Use Case | Example |
|---------|----------|---------|
| `Should Be Equal As Strings` | Exact string match | `Should Be Equal  ${json}[title]  My Post` |
| `Should Be Equal As Integers` | Exact integer match | `Should Be Equal As Integers  ${json}[id]  1` |
| `Should Contain` | Substring check | `Should Contain  ${json}[email]  @` |
| `Should Be True` | Boolean expression | `Should Be True  ${count} > 0` |
| `Should Not Be Empty` | Non-empty check | `Should Not Be Empty  ${json}[body]` |

---

### Q50: How do you test negative scenarios?

**Answer:**
```robot
# Use expected_status=any to prevent auto-failure
${response}=    GET On Session    api    /posts/9999    expected_status=any
Should Be Equal As Integers    ${response.status_code}    404
```

> "Key: use `expected_status=any`, then manually assert. Without it, RF fails the test before you can inspect the response."

---

## 8. Scenario-Based Questions

### Q51: The API adds a new required field to the response. How does your framework catch it?

**Answer:**
> "Our JSON Schema validation catches it automatically. If the schema has `additionalProperties: false`, a new field causes validation failure. If we use `required` arrays, a missing field also fails.
>
> This is why **contract testing** via schemas is more robust than asserting individual fields."

---

### Q52: The dev and staging APIs have different base URLs. How do you handle it?

**Answer:**
> "Environment YAML configs:
> - `dev.yaml`: `api.base_url: https://dev-api.example.com`
> - `staging.yaml`: `api.base_url: https://staging-api.example.com`
>
> Run with `--variable ENV:staging` and `variables.py` loads the right URL. Tests are environment-agnostic."

---

### Q53: A test needs to create a resource, use it in 3 tests, then delete it. How?

**Answer:**
```robot
Suite Setup       Setup Test Data
Suite Teardown    Cleanup Test Data

*** Keywords ***
Setup Test Data
    Create API Session
    ${resp}=    Create New Post    Suite Test Post    Body    1
    Set Suite Variable    ${SUITE_POST_ID}    ${resp.json()}[id]

Cleanup Test Data
    Delete Post    ${SUITE_POST_ID}
    Delete All Sessions
```

> "Use Suite Setup to create, Suite Variable to share, Suite Teardown to clean up."

---

### Q54: How do you test API rate limiting?

**Answer:**
```robot
Test Rate Limiting
    FOR    ${i}    IN RANGE    1    50
        ${resp}=    GET On Session    api    /posts/1    expected_status=any
        IF    ${resp.status_code} == 429
            Log    Rate limited after ${i} requests    console=True
            Should Be True    ${i} >= 10    Rate limit too aggressive
            RETURN
        END
    END
```

---

### Q55: How would you add database validation alongside API tests?

**Answer:**
> "Create a new Python library `libraries/db_helper.py`:
> ```python
> class DBHelper:
>     ROBOT_LIBRARY_SCOPE = 'SUITE'
>
>     def __init__(self, connection_string=''):
>         self._conn = connect(connection_string)
>
>     @keyword('Verify Record In Database')
>     def verify_record(self, table, column, value):
>         ...
> ```
> Import in `common.resource` and use in tests:
> ```robot
> Verify Record In Database    posts    title    My New Post
> ```"

---

### Q56: How do you test file upload APIs?

**Answer:**
```robot
Test File Upload
    ${file_data}=    Get Binary File    ${CURDIR}/test_file.pdf
    ${files}=    Create Dictionary    file=${file_data}
    ${response}=    POST On Session    api    /upload    files=${files}
    Should Be Equal As Integers    ${response.status_code}    200
```

---

### Q57: Team member asks: "Should I put logic in .robot or .py?" What's your guidance?

**Answer:**
> "**Use .robot/.resource for:**
> - Test orchestration (Given/When/Then flow)
> - Keyword composition (calling other keywords in sequence)
> - Simple assertions and logging
>
> **Use .py for:**
> - String manipulation, date parsing, complex conditionals
> - External library calls (DB, file I/O, encryption)
> - Data generation with randomization
> - Anything needing loops over large datasets
>
> **Rule of thumb**: If it needs `Evaluate` with complex Python expressions, move it to a `.py` library."

---

### Q58: How do you ensure tests are independent (no test pollution)?

**Answer:**
> "1. **Dynamic data** — `data_generator.py` creates unique payloads with UUIDs
> 2. **Suite Setup/Teardown** — Each suite creates/destroys its own session
> 3. **No shared state between suites** — Suite variables are scoped to one suite
> 4. **No dependency on execution order** — Each test can run independently
> 5. **Mock API** — JSONPlaceholder doesn't persist changes, so POST/PUT/DELETE are idempotent"

---

### Q59: The test report shows 89/90 passed. How do you debug the failure?

**Answer:**
> "1. Open `log.html` → search for FAIL → see the exact keyword that failed
> 2. Check the screenshot/request/response logged at the failure point
> 3. Look at `execution_summary.json` → `failed_tests` array shows name, suite, error message
> 4. Re-run just the failed test: `robot --rerunfailed output.xml tests/`
> 5. Add `--loglevel DEBUG` for more verbose output"

---

### Q60: How would you add parallel test execution?

**Answer:**
> "Use `pabot` (Parallel Robot Framework):
> ```bash
> pip install robotframework-pabot
> pabot --processes 4 tests/
> ```
> Each suite runs in a separate process. Our suite-level sessions are isolated, so parallelization works out of the box."

---

## 9. Quick Fire Round

### Q61: What does `RETURN` do?
> Returns a value from a keyword to the caller. Replaced `[Return]` in RF 5+.

### Q62: Difference between `Log` and `Log To Console`?
> `Log` writes to log.html. `Log To Console` writes to terminal. `Log ... console=True` does both.

### Q63: What is `expected_status=any`?
> Tells RequestsLibrary to accept any HTTP status without failing. Essential for negative testing.

### Q64: How do you read environment variables in RF?
> `${value}=    Get Environment Variable    API_KEY    default=fallback`

### Q65: What is the `FOR IN ZIP` loop?
> Iterates over multiple lists in parallel:
> `FOR ${a} ${b} IN ZIP ${list1} ${list2}`

### Q66: What does `Set Suite Variable` do?
> Makes a variable available to all tests and keywords within the current suite.

### Q67: How do you run a single test by name?
> `robot --test "My Test Name" tests/`

### Q68: What is a `__init__.robot` file?
> Suite initialization file. Runs setup/teardown for all tests in its directory.

### Q69: What is JSONPath `$` and `$.data[*].id`?
> `$` = root. `$.data[*].id` = all `id` fields from every item in the `data` array.

### Q70: What is idempotency?
> Calling the operation multiple times has the same effect as once. GET, PUT, DELETE are idempotent. POST is not.

---

## 💡 General Interview Tips

1. **Always mention your project numbers**: "90 tests, 28 BDD, 5 Python libraries, 4 environments"
2. **Use the word "enterprise"**: "enterprise config management", "enterprise reporting"
3. **Show layered thinking**: "We separate tests, resources, libraries, and config into distinct layers"
4. **Mention CI/CD unprompted**: "Our GitHub Actions pipeline runs tests on every PR"
5. **Know PUT vs PATCH cold**: It's asked in 90% of API testing interviews
6. **Talk about BDD proactively**: "We support both technical and BDD-style tests for different audiences"
7. **Mention Python integration**: "We write custom Python libraries for complex logic like data generation and schema validation"

**Good luck with your interview today! 🚀**
