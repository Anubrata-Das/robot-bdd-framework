# 🎯 Robot Framework API Testing — Interview Questions & Answers

> **40+ questions** organized from basic to advanced.
> Each answer includes explanations and code examples where relevant.

---

## Table of Contents

1. [Fundamentals (Q1–Q8)](#1-fundamentals)
2. [RequestsLibrary (Q9–Q14)](#2-requestslibrary)
3. [HTTP Methods (Q15–Q19)](#3-http-methods)
4. [Response Handling (Q20–Q24)](#4-response-handling)
5. [Data-Driven Testing (Q25–Q28)](#5-data-driven-testing)
6. [Authentication (Q29–Q32)](#6-authentication)
7. [Advanced Topics (Q33–Q37)](#7-advanced-topics)
8. [Best Practices & Scenarios (Q38–Q42)](#8-best-practices--scenarios)
9. [Bonus: Rapid Fire (Q43–Q52)](#9-bonus-rapid-fire)

---

## 1. Fundamentals

### Q1: What is Robot Framework and why is it used for API testing?

**Answer:**
Robot Framework is an **open-source, keyword-driven** test automation framework built on Python. It uses a human-readable tabular syntax for writing test cases.

**Why it's used for API testing:**
- **Easy to read**: Non-programmers can understand test cases
- **Rich library ecosystem**: `RequestsLibrary` for HTTP, `JSONLibrary` for JSON parsing
- **Built-in reporting**: Auto-generates HTML reports and logs
- **Extensible**: Custom keywords in Python or Robot syntax
- **Data-driven**: Built-in support for template-based parameterized testing
- **CI/CD friendly**: Easy integration with Jenkins, GitLab CI, etc.

---

### Q2: What are the four main sections of a `.robot` file?

**Answer:**

| Section | Purpose | Example |
|---------|---------|---------|
| `*** Settings ***` | Import libraries, resources, setup/teardown | `Library    RequestsLibrary` |
| `*** Variables ***` | Define variables used across the file | `${BASE_URL}    https://api.com` |
| `*** Test Cases ***` | Define actual test cases | `My Test    GET On Session    ...` |
| `*** Keywords ***` | Define custom reusable keywords | Business logic in keyword form |

All sections are optional, but a test file needs at least `*** Test Cases ***`.

---

### Q3: What is the difference between a Library and a Resource in Robot Framework?

**Answer:**

| Aspect | Library | Resource |
|--------|---------|----------|
| **Written in** | Python (`.py`) | Robot Framework (`.resource` or `.robot`) |
| **Contains** | Python functions exposed as keywords | Keywords, variables, and settings |
| **Import syntax** | `Library    LibraryName` | `Resource    path/to/file.resource` |
| **Use case** | Low-level technical capabilities | High-level business logic keywords |
| **Example** | `RequestsLibrary`, `Collections` | `common.resource`, `api_keywords.resource` |

```robot
*** Settings ***
Library     RequestsLibrary                  # Python library
Resource    ../resources/common.resource     # Resource file
Variables   ../resources/variables.py        # Python variables
```

---

### Q4: Explain the difference between Suite Setup, Test Setup, Suite Teardown, and Test Teardown.

**Answer:**

```
Suite Setup     → Runs ONCE before ALL tests in the suite
  Test Setup    → Runs before EACH test case
    Test        → The actual test execution
  Test Teardown → Runs after EACH test (even if test fails!)
Suite Teardown  → Runs ONCE after ALL tests in the suite
```

**Practical example for API testing:**
```robot
Suite Setup       Create Session    api    https://reqres.in    # Create session once
Suite Teardown    Delete All Sessions                           # Clean up all sessions
Test Setup        Log    Starting: ${TEST NAME}                 # Log each test start
Test Teardown     Log    Finished: ${TEST NAME}                 # Log each test end
```

> [!IMPORTANT]
> **Teardowns always execute**, even when the test fails. This makes them ideal for cleanup operations like deleting test data.

---

### Q5: What are the different variable types in Robot Framework?

**Answer:**

| Syntax | Type | Example | Use Case |
|--------|------|---------|----------|
| `${var}` | **Scalar** | `${name}=    Set Variable    John` | Single values (string, int, object) |
| `@{var}` | **List** | `@{list}=    Create List    a    b    c` | Ordered collections |
| `&{var}` | **Dictionary** | `&{dict}=    Create Dictionary    k=v` | Key-value pairs (JSON bodies) |
| `%{var}` | **Environment** | `%{HOME}`, `%{API_KEY}` | OS environment variables |

**Variable scopes:**
- **Local**: Available only within current test/keyword
- **Test**: `Set Test Variable` — available in current test + its keywords
- **Suite**: `Set Suite Variable` — available to all tests in the suite
- **Global**: `Set Global Variable` — available everywhere

---

### Q6: How do you install Robot Framework and the necessary API testing libraries?

**Answer:**
```bash
# Install Robot Framework
pip install robotframework

# Install API testing libraries
pip install robotframework-requests      # HTTP requests
pip install robotframework-jsonlibrary   # JSONPath queries
pip install robotframework-datadriver    # Data-driven from CSV/Excel

# Verify installation
robot --version
pip list | grep robot
```

---

### Q7: What is the separator syntax in Robot Framework?

**Answer:**
Robot Framework uses **2 or more spaces** (or a tab) as the separator between keywords and arguments.

```robot
# CORRECT — 2+ spaces between elements
Should Be Equal As Integers    ${response.status_code}    200

# WRONG — single space (RF treats it as part of the keyword name)
Should Be Equal As Integers ${response.status_code} 200
```

> [!CAUTION]
> This is a common source of bugs! Always use **at least 2 spaces** between keyword name and arguments, and between each argument.

---

### Q8: What are Tags in Robot Framework and how are they used?

**Answer:**
Tags are **labels** attached to test cases for categorization, filtering, and reporting.

```robot
*** Test Cases ***
Login Test
    [Tags]    smoke    auth    regression    PRIORITY-1
    # test code here

*** Settings ***
# Apply tags to ALL tests in the suite
Force Tags       regression
Default Tags     medium-priority
```

**Usage in execution:**
```bash
robot --include smoke tests/              # Run only smoke tests
robot --exclude slow tests/               # Skip slow tests
robot --include smoke --exclude wip tests/ # Combine filters
```

**Tag statistics** appear automatically in the generated HTML reports.

---

## 2. RequestsLibrary

### Q9: What is `RequestsLibrary` and how does it work?

**Answer:**
`RequestsLibrary` is a Robot Framework library that wraps Python's `requests` module. It provides keywords for making HTTP requests.

**Key concept: Session-based architecture**
```robot
# 1. Create a session (connection pool to a base URL)
Create Session    myapi    https://api.example.com    verify=${True}

# 2. Use the session for requests (only provide the path)
${response}=    GET On Session     myapi    /users
${response}=    POST On Session    myapi    /users    json=${body}

# 3. Clean up
Delete All Sessions
```

**Benefits of sessions:**
- Connection reuse (performance)
- Shared headers and cookies
- Base URL management
- Connection pooling

---

### Q10: What is the difference between `GET On Session` and the old `Get Request` keyword?

**Answer:**

| Old (Deprecated) | New (Current) |
|-------------------|---------------|
| `Get Request` | `GET On Session` |
| `Post Request` | `POST On Session` |
| `Put Request` | `PUT On Session` |
| `Patch Request` | `PATCH On Session` |
| `Delete Request` | `DELETE On Session` |

The **"On Session"** keywords are the modern API (since RequestsLibrary v0.9+). They:
- Require a session to be created first
- Support `expected_status` parameter
- Have better error reporting
- Follow RESTful naming conventions

```robot
# OLD (deprecated) — Don't use
${response}=    Get Request    alias    /api/users

# NEW (current) — Use this
${response}=    GET On Session    alias    /api/users    expected_status=200
```

---

### Q11: How do you pass query parameters in a GET request?

**Answer:**
```robot
# Method 1: Using params dictionary (RECOMMENDED)
${params}=    Create Dictionary    page=2    per_page=5    sort=name
${response}=    GET On Session    api    /users    params=${params}
# Results in: /users?page=2&per_page=5&sort=name

# Method 2: Directly in the URL (not recommended)
${response}=    GET On Session    api    /users?page=2&per_page=5
```

> [!TIP]
> Always use the `params` dictionary method — it handles URL encoding automatically and is cleaner.

---

### Q12: How do you send a JSON body in a POST request?

**Answer:**
```robot
# Method 1: Create Dictionary (most common)
${body}=    Create Dictionary    name=John    job=Tester    age=${30}
${response}=    POST On Session    api    /users    json=${body}

# Method 2: Nested JSON
${address}=    Create Dictionary    street=123 Main St    city=NYC
${body}=    Create Dictionary    name=John    address=${address}
${response}=    POST On Session    api    /users    json=${body}

# Method 3: From Python variables file
# variables.py: NEW_USER = {"name": "John", "job": "Tester"}
${response}=    POST On Session    api    /users    json=${NEW_USER}
```

**Important**: Use `json=` (not `data=`) for JSON payloads. The `json=` parameter automatically:
- Serializes the dictionary to JSON
- Sets `Content-Type: application/json`

---

### Q13: What does the `expected_status` parameter do?

**Answer:**
It tells RequestsLibrary what status code to expect. If the actual status doesn't match, the keyword **automatically fails**:

```robot
# Expect 200 — fails if not 200
${response}=    GET On Session    api    /users    expected_status=200

# Expect 201 — fails if not 201
${response}=    POST On Session    api    /users    json=${body}    expected_status=201

# Accept ANY status (for negative testing)
${response}=    GET On Session    api    /users/999    expected_status=any
Should Be Equal As Integers    ${response.status_code}    404

# Expect specific error status
${response}=    POST On Session    api    /register    json=${body}    expected_status=400
```

> [!IMPORTANT]
> For **negative tests** (where you expect errors), always use `expected_status=any`, then manually assert the status code. Otherwise, the keyword fails before you can check the response body.

---

### Q14: How do you handle custom headers and authentication headers?

**Answer:**
```robot
# Set headers at session level (applies to all requests)
&{headers}=    Create Dictionary    Content-Type=application/json    X-API-Key=abc123
Create Session    api    https://api.com    headers=${headers}

# Set headers per request (overrides session headers)
&{auth_headers}=    Create Dictionary    Authorization=Bearer ${token}
${response}=    GET On Session    api    /protected    headers=${auth_headers}

# Using environment variables for secrets
${api_key}=    Get Environment Variable    API_KEY    default=test-key
&{headers}=    Create Dictionary    Authorization=ApiKey ${api_key}
```

---

## 3. HTTP Methods

### Q15: Explain all HTTP methods and when to use each.

**Answer:**

| Method | Purpose | Idempotent | Request Body | Typical Status |
|--------|---------|------------|-------------|----------------|
| **GET** | Retrieve data | ✅ Yes | No | 200 OK |
| **POST** | Create resource | ❌ No | Yes | 201 Created |
| **PUT** | Full update/replace | ✅ Yes | Yes | 200 OK |
| **PATCH** | Partial update | ❌ No | Yes | 200 OK |
| **DELETE** | Remove resource | ✅ Yes | Optional | 204 No Content |
| **HEAD** | Get headers only | ✅ Yes | No | 200 OK |
| **OPTIONS** | Get allowed methods | ✅ Yes | No | 200 OK |

**Idempotent** = calling it multiple times has the same effect as calling it once.

---

### Q16: What is the difference between PUT and PATCH?

**Answer:**
This is one of the **most asked** interview questions!

| Aspect | PUT | PATCH |
|--------|-----|-------|
| **Update type** | **Full replacement** | **Partial update** |
| **Body content** | All fields required | Only changed fields |
| **Missing fields** | Set to null/default | Left unchanged |
| **Idempotent** | Yes | Not guaranteed |

```robot
# Original user: {name: "John", job: "Tester", email: "john@test.com"}

# PUT — replaces entire resource
${put_body}=    Create Dictionary    name=John Updated    job=Senior Tester
# Result: {name: "John Updated", job: "Senior Tester"}
# Note: email is gone because it wasn't included!

# PATCH — updates only specified fields
${patch_body}=    Create Dictionary    job=Senior Tester
# Result: {name: "John", job: "Senior Tester", email: "john@test.com"}
# Note: name and email are preserved!
```

---

### Q17: What status codes should you validate for each HTTP method?

**Answer:**

| Scenario | Expected Status | Description |
|----------|----------------|-------------|
| GET success | `200 OK` | Resource found and returned |
| GET not found | `404 Not Found` | Resource doesn't exist |
| POST success | `201 Created` | Resource created |
| POST bad data | `400 Bad Request` | Invalid request body |
| PUT success | `200 OK` | Resource fully updated |
| PATCH success | `200 OK` | Resource partially updated |
| DELETE success | `204 No Content` | Resource deleted, no body |
| Auth failure | `401 Unauthorized` | Not authenticated |
| Permission denied | `403 Forbidden` | Authenticated but not authorized |
| Server error | `500 Internal Server Error` | Server-side failure |

---

### Q18: What is idempotency and why does it matter in API testing?

**Answer:**
An operation is **idempotent** if performing it multiple times produces the same result as performing it once.

| Method | Idempotent? | Why? |
|--------|------------|------|
| GET | ✅ | Reading doesn't change data |
| PUT | ✅ | Replacing with same data gives same result |
| DELETE | ✅ | Deleting an already-deleted resource is a no-op |
| POST | ❌ | Each POST typically creates a new resource |
| PATCH | ❌ | Depends on implementation (e.g., `increment by 1`) |

**Why it matters for testing**: You should test that idempotent methods truly are idempotent — calling DELETE twice should not error on the second call.

---

### Q19: How do you test DELETE and verify the resource is actually deleted?

**Answer:**
```robot
Verify Delete Flow
    # Step 1: Create a resource
    ${response}=    POST On Session    api    /api/users    json=${body}
    ${user_id}=    Set Variable    ${response.json()}[id]

    # Step 2: Verify it exists
    ${get_resp}=    GET On Session    api    /api/users/${user_id}
    Should Be Equal As Integers    ${get_resp.status_code}    200

    # Step 3: Delete it
    ${del_resp}=    DELETE On Session    api    /api/users/${user_id}    expected_status=204
    Should Be Empty    ${del_resp.text}    # 204 has no body

    # Step 4: Verify it's gone
    ${verify_resp}=    GET On Session    api    /api/users/${user_id}    expected_status=any
    Should Be Equal As Integers    ${verify_resp.status_code}    404
```

---

## 4. Response Handling

### Q20: How do you extract and validate data from a JSON response?

**Answer:**
```robot
${response}=    GET On Session    api    /api/users/2

# Get the full JSON as a dictionary
${json}=    Set Variable    ${response.json()}

# Access top-level key
${data}=    Get From Dictionary    ${json}    data

# Access nested values (Python-style)
Log    ${json}[data][first_name]
Log    ${json}[data][email]

# Validate values
Should Be Equal As Strings    ${data}[first_name]    Janet
Should Be Equal As Integers    ${data}[id]    2
Should Contain    ${data}[email]    @

# Check key existence
Dictionary Should Contain Key    ${json}    data
Dictionary Should Contain Key    ${data}    avatar
```

---

### Q21: How do you validate the structure/schema of a JSON response?

**Answer:**
```robot
Validate User List Schema
    ${response}=    GET On Session    api    /api/users
    ${json}=    Set Variable    ${response.json()}

    # 1. Validate required top-level keys exist
    Dictionary Should Contain Key    ${json}    page
    Dictionary Should Contain Key    ${json}    per_page
    Dictionary Should Contain Key    ${json}    total
    Dictionary Should Contain Key    ${json}    total_pages
    Dictionary Should Contain Key    ${json}    data

    # 2. Validate data types
    ${page}=    Get From Dictionary    ${json}    page
    Should Be True    isinstance(${page}, int)

    # 3. Validate each item in the array
    ${data}=    Get From Dictionary    ${json}    data
    FOR    ${user}    IN    @{data}
        Dictionary Should Contain Key    ${user}    id
        Dictionary Should Contain Key    ${user}    email
        Dictionary Should Contain Key    ${user}    first_name
        Dictionary Should Contain Key    ${user}    last_name
        Should Contain    ${user}[email]    @         # Email format
        Should Start With    ${user}[avatar]    https  # Avatar URL
    END
```

---

### Q22: How do you validate response headers?

**Answer:**
```robot
Validate Headers
    ${response}=    GET On Session    api    /api/users

    # Check header exists
    Dictionary Should Contain Key    ${response.headers}    Content-Type

    # Validate header value
    Should Contain    ${response.headers}[Content-Type]    application/json

    # Check for security headers
    Dictionary Should Contain Key    ${response.headers}    X-Content-Type-Options
    # etc.
```

---

### Q23: How do you measure and validate API response time?

**Answer:**
```robot
Validate Performance
    ${response}=    GET On Session    api    /api/users

    # Method 1: Using elapsed property
    ${seconds}=    Set Variable    ${response.elapsed.total_seconds()}
    ${ms}=    Evaluate    ${seconds} * 1000
    Should Be True    ${ms} < 3000    msg=Response took ${ms}ms (limit: 3000ms)

    # Method 2: Custom keyword
    Verify Response Time Is Acceptable    ${response}    3000

*** Keywords ***
Verify Response Time Is Acceptable
    [Arguments]    ${response}    ${max_ms}=5000
    ${ms}=    Evaluate    ${response.elapsed.total_seconds()} * 1000
    Should Be True    ${ms} < ${max_ms}
    ...    msg=Response took ${ms}ms which exceeds ${max_ms}ms limit
```

---

### Q24: What is JSONPath and how do you use it in Robot Framework?

**Answer:**
JSONPath is a query language for JSON (similar to XPath for XML).

```robot
Library    JSONLibrary

*** Test Cases ***
JSONPath Examples
    ${response}=    GET On Session    api    /api/users
    ${json}=    Convert To Dictionary    ${response.json()}

    # $.data[0].email → First user's email
    ${first_email}=    Get Value From Json    ${json}    $.data[0].email
    Log    ${first_email}[0]

    # $.data[*].id → All user IDs
    ${all_ids}=    Get Value From Json    ${json}    $.data[*].id
    Log    ${all_ids}

    # $.page → Top-level page number
    ${page}=    Get Value From Json    ${json}    $.page
    Should Be Equal As Integers    ${page}[0]    1
```

---

## 5. Data-Driven Testing

### Q25: What is data-driven testing in Robot Framework?

**Answer:**
Data-driven testing runs the **same test logic** with **different sets of data**. Robot Framework supports this via:

1. **Test Templates** — Same keyword with different arguments per test case
2. **FOR loops** — Iterate over data within a single test
3. **DataDriver library** — Read data from CSV/Excel/JSON files

This is critical for testing APIs with **multiple valid/invalid inputs** without duplicating test code.

---

### Q26: How do you implement data-driven tests using Test Templates?

**Answer:**
```robot
*** Test Cases ***
# Each line below is a separate test case with different data
Create Admin User
    [Template]    Create And Verify User
    Admin User    Administrator    201

Create Regular User
    [Template]    Create And Verify User
    Regular User    Employee    201

Create Guest User
    [Template]    Create And Verify User
    Guest User    Viewer    201

*** Keywords ***
Create And Verify User
    [Arguments]    ${name}    ${role}    ${expected_status}
    ${body}=    Create Dictionary    name=${name}    job=${role}
    ${response}=    POST On Session    api    /api/users    json=${body}
    ...    expected_status=${expected_status}
    Should Be Equal As Strings    ${response.json()}[name]    ${name}
    Should Be Equal As Strings    ${response.json()}[job]    ${role}
```

**Benefits**: Each template row is a **separate test case** in the report, so you can see exactly which data combination failed.

---

### Q27: How do you use the DataDriver library with CSV files?

**Answer:**

**users.csv:**
```csv
name,job,expected_status
Alice,QA Engineer,201
Bob,Developer,201
Carol,DevOps,201
```

**test_with_csv.robot:**
```robot
*** Settings ***
Library    DataDriver    file=data/users.csv    dialect=unix
Test Template    Create And Verify User

*** Test Cases ***
Create User ${name} with job ${job}
    # Arguments automatically injected from CSV columns

*** Keywords ***
Create And Verify User
    [Arguments]    ${name}    ${job}    ${expected_status}
    ${body}=    Create Dictionary    name=${name}    job=${job}
    ${response}=    POST On Session    api    /api/users    json=${body}
    Should Be Equal As Integers    ${response.status_code}    ${expected_status}
```

---

### Q28: How do you use FOR loops for data-driven testing?

**Answer:**
```robot
# Simple FOR loop
FOR    ${id}    IN    1    2    3    4    5
    ${response}=    GET On Session    api    /api/users/${id}
    Should Be Equal As Integers    ${response.status_code}    200
END

# FOR IN RANGE
FOR    ${i}    IN RANGE    1    6
    ${response}=    GET On Session    api    /api/users/${i}
    Should Be Equal As Integers    ${response.status_code}    200
END

# FOR IN ZIP (parallel lists)
@{names}=    Create List    Alice    Bob    Carol
@{jobs}=     Create List    QA       Dev    DevOps
FOR    ${name}    ${job}    IN ZIP    ${names}    ${jobs}
    ${body}=    Create Dictionary    name=${name}    job=${job}
    ${response}=    POST On Session    api    /api/users    json=${body}
    Should Be Equal As Integers    ${response.status_code}    201
END
```

---

## 6. Authentication

### Q29: How do you test authentication flows in Robot Framework?

**Answer:**
```robot
Test Login Flow
    # Step 1: Login to get token
    ${body}=    Create Dictionary    email=user@test.com    password=secret
    ${response}=    POST On Session    api    /api/login    json=${body}
    Should Be Equal As Integers    ${response.status_code}    200
    ${token}=    Set Variable    ${response.json()}[token]

    # Step 2: Use token for authenticated requests
    &{auth_headers}=    Create Dictionary    Authorization=Bearer ${token}
    ${protected_resp}=    GET On Session    api    /api/protected    headers=${auth_headers}
    Should Be Equal As Integers    ${protected_resp.status_code}    200
```

---

### Q30: What negative authentication tests should you write?

**Answer:**

```robot
# 1. Missing credentials
Missing Password
    ${body}=    Create Dictionary    email=user@test.com
    ${response}=    POST On Session    api    /api/login    json=${body}    expected_status=any
    Should Be Equal As Integers    ${response.status_code}    400
    Should Be Equal As Strings    ${response.json()}[error]    Missing password

# 2. Invalid credentials
Wrong Password
    ${body}=    Create Dictionary    email=user@test.com    password=wrong
    ${response}=    POST On Session    api    /api/login    json=${body}    expected_status=any
    Should Be Equal As Integers    ${response.status_code}    400

# 3. Missing auth header
No Token Provided
    ${response}=    GET On Session    api    /api/protected    expected_status=any
    Should Be Equal As Integers    ${response.status_code}    401

# 4. Invalid/expired token
Expired Token
    &{headers}=    Create Dictionary    Authorization=Bearer expired_token_here
    ${response}=    GET On Session    api    /api/protected    headers=${headers}    expected_status=any
    Should Be Equal As Integers    ${response.status_code}    401

# 5. Empty body
Empty Request Body
    ${body}=    Create Dictionary
    ${response}=    POST On Session    api    /api/login    json=${body}    expected_status=any
    Should Be Equal As Integers    ${response.status_code}    400
```

---

### Q31: How do you handle Bearer tokens across multiple tests?

**Answer:**
```robot
*** Settings ***
Suite Setup    Login And Store Token

*** Keywords ***
Login And Store Token
    Create Session    api    https://api.example.com
    ${body}=    Create Dictionary    email=user@test.com    password=secret
    ${response}=    POST On Session    api    /api/login    json=${body}
    ${token}=    Set Variable    ${response.json()}[token]
    # Store token as suite variable — available to ALL tests in suite
    Set Suite Variable    ${AUTH_TOKEN}    ${token}

Make Authenticated Request
    [Arguments]    ${method}    ${endpoint}    ${body}=${None}
    &{headers}=    Create Dictionary    Authorization=Bearer ${AUTH_TOKEN}
    IF    '${method}' == 'GET'
        ${response}=    GET On Session    api    ${endpoint}    headers=${headers}
    ELSE IF    '${method}' == 'POST'
        ${response}=    POST On Session    api    ${endpoint}    json=${body}    headers=${headers}
    END
    RETURN    ${response}
```

---

### Q32: How do you test API key authentication?

**Answer:**
```robot
# API key in header
&{headers}=    Create Dictionary    X-API-Key=${API_KEY}
${response}=    GET On Session    api    /api/data    headers=${headers}

# API key in query parameter
${params}=    Create Dictionary    api_key=${API_KEY}
${response}=    GET On Session    api    /api/data    params=${params}

# Test with invalid API key
&{bad_headers}=    Create Dictionary    X-API-Key=invalid_key_123
${response}=    GET On Session    api    /api/data    headers=${bad_headers}    expected_status=any
Should Be Equal As Integers    ${response.status_code}    401
```

---

## 7. Advanced Topics

### Q33: What is response chaining and why is it important?

**Answer:**
Response chaining is using the **output of one API call as input to the next**. It's essential for testing realistic workflows.

```robot
Full CRUD Chain
    # CREATE → returns ID
    ${body}=    Create Dictionary    name=Test User    job=Dev
    ${create}=    POST On Session    api    /api/users    json=${body}    expected_status=201
    ${user_id}=    Set Variable    ${create.json()}[id]

    # READ → uses the ID from CREATE
    ${read}=    GET On Session    api    /api/users/${user_id}

    # UPDATE → uses the same ID
    ${update_body}=    Create Dictionary    name=Updated User    job=Lead
    ${update}=    PUT On Session    api    /api/users/${user_id}    json=${update_body}

    # DELETE → uses the same ID
    ${delete}=    DELETE On Session    api    /api/users/${user_id}    expected_status=204
```

---

### Q34: How do you handle TRY/EXCEPT in Robot Framework?

**Answer:**
```robot
Graceful Error Handling
    TRY
        ${response}=    GET On Session    api    /api/risky-endpoint    expected_status=200
        Log    Request succeeded
    EXCEPT    *HTTPError*    type=GLOB
        Log    HTTP error occurred — handling gracefully
    EXCEPT    *ConnectionError*    type=GLOB
        Log    Connection failed — is the server running?
    EXCEPT    AS    ${error}
        Log    Unexpected error: ${error}
        Fail    Unhandled error: ${error}
    FINALLY
        Log    This runs regardless of success or failure
    END
```

---

### Q35: How do you run tests in parallel?

**Answer:**
Use **Pabot** (Parallel Robot):

```bash
# Install
pip install robotframework-pabot

# Run tests in parallel
pabot --processes 4 tests/

# Run suites in parallel
pabot --pabotlib tests/

# Output to specific directory
pabot --processes 4 --outputdir results tests/
```

---

### Q36: How do you integrate Robot Framework with CI/CD (Jenkins/GitLab)?

**Answer:**

**Jenkins Pipeline:**
```groovy
pipeline {
    stages {
        stage('Install') {
            steps {
                sh 'pip install -r requirements.txt'
            }
        }
        stage('Test') {
            steps {
                sh 'robot --outputdir results --include regression tests/'
            }
        }
    }
    post {
        always {
            robot outputPath: 'results', passThreshold: 95.0
        }
    }
}
```

**GitLab CI:**
```yaml
api-tests:
  stage: test
  script:
    - pip install -r requirements.txt
    - robot --outputdir results tests/
  artifacts:
    paths:
      - results/
    when: always
```

---

### Q37: How do you handle dynamic/environment-based URLs?

**Answer:**
```robot
# Method 1: Command-line variables
# robot --variable BASE_URL:https://staging.api.com tests/

# Method 2: Environment variables
${url}=    Get Environment Variable    API_URL    default=https://reqres.in
Create Session    api    ${url}

# Method 3: Python variables file with logic
# variables.py:
import os
ENV = os.getenv("TEST_ENV", "staging")
URLS = {
    "dev": "https://dev-api.example.com",
    "staging": "https://staging-api.example.com",
    "production": "https://api.example.com"
}
BASE_URL = URLS.get(ENV, URLS["staging"])
```

---

## 8. Best Practices & Scenarios

### Q38: How would you structure a large API testing project?

**Answer:**
```
project/
├── tests/
│   ├── users/
│   │   ├── get_users.robot
│   │   ├── create_users.robot
│   │   └── update_users.robot
│   ├── auth/
│   │   ├── login.robot
│   │   └── register.robot
│   └── orders/
│       └── order_flow.robot
├── resources/
│   ├── common.resource          # Session creation, shared keywords
│   ├── user_keywords.resource   # User-specific keywords
│   ├── auth_keywords.resource   # Auth-specific keywords
│   └── variables.py             # All variables centralized
├── data/
│   ├── test_data.json
│   └── users.csv
├── libraries/
│   └── CustomLibrary.py         # Custom Python keywords
├── results/                     # gitignored
├── requirements.txt
└── README.md
```

**Key principles:**
- **One resource file per feature** (users, auth, orders)
- **Separate test data** from test logic
- **Common resource** for shared setup/keywords
- **Variables in Python** for complex/dynamic data

---

### Q39: How do you handle test data cleanup?

**Answer:**
```robot
*** Settings ***
Suite Teardown    Cleanup Test Data

*** Test Cases ***
Create And Use Resource
    ${response}=    POST On Session    api    /api/users    json=${body}    expected_status=201
    ${id}=    Set Variable    ${response.json()}[id]
    # Store for cleanup
    Append To List    ${CREATED_IDS}    ${id}

*** Keywords ***
Cleanup Test Data
    [Documentation]    Deletes all resources created during the test suite
    FOR    ${id}    IN    @{CREATED_IDS}
        TRY
            DELETE On Session    api    /api/users/${id}    expected_status=any
        EXCEPT
            Log    Failed to delete user ${id}    level=WARN
        END
    END
```

---

### Q40: What are common API testing scenarios you should always cover?

**Answer:**

| Category | Scenarios |
|----------|-----------|
| **Happy path** | Valid CRUD operations |
| **Authentication** | Valid/invalid/missing/expired tokens |
| **Validation** | Missing required fields, invalid types, boundary values |
| **Error handling** | 400, 401, 403, 404, 500 responses |
| **Pagination** | First page, last page, invalid page, per_page limits |
| **Search/filter** | Valid filters, empty results, special characters |
| **Performance** | Response time under threshold |
| **Idempotency** | PUT and DELETE called multiple times |
| **Concurrency** | Same resource updated simultaneously |
| **Rate limiting** | Verify 429 responses when limit exceeded |

---

### Q41: How do you generate custom HTML reports?

**Answer:**
```bash
# Standard reports (automatic)
robot --outputdir results tests/
# Generates: report.html, log.html, output.xml

# Custom report title
robot --reporttitle "API Regression Results" --logtitle "Detailed API Log" tests/

# Merge multiple outputs
rebot --merge results1/output.xml results2/output.xml

# Re-process output with different settings
rebot --reporttitle "Combined Report" --output combined.xml results/output.xml

# Filter report by tag
rebot --include smoke results/output.xml
```

---

### Q42: How do you debug failing API tests?

**Answer:**

```bash
# 1. Run with DEBUG log level
robot --loglevel DEBUG tests/failing_test.robot

# 2. Run with TRACE for maximum detail
robot --loglevel TRACE tests/failing_test.robot

# 3. Add debug logging in tests
Log    Request body: ${body}    level=DEBUG
Log    Response: ${response.text}    console=True
Log    Status: ${response.status_code}    console=True
Log    Headers: ${response.headers}    console=True

# 4. Use the Log Response Details keyword
Log Response Details    ${response}

# 5. Dry run to check syntax
robot --dryrun tests/
```

---

## 9. Bonus: Rapid Fire

### Q43: What file extensions does Robot Framework support?
`.robot`, `.resource`, `.py` (for libraries/variables)

### Q44: How do you skip a test?
```robot
Skip    Skipping this test because...
Skip If    '${ENV}' == 'prod'    Not running in production
```

### Q45: What is the `RETURN` keyword?
Returns a value from a keyword. Replaced the old `[Return]` setting.
```robot
My Keyword
    ${result}=    Set Variable    42
    RETURN    ${result}
```

### Q46: How do you set a test timeout?
```robot
*** Test Cases ***
Timeout Test
    [Timeout]    30s
    # Test code

*** Settings ***
Test Timeout    1 minute    # Suite-wide timeout
```

### Q47: What is `Evaluate` used for?
Executes Python expressions:
```robot
${result}=    Evaluate    2 + 2
${ms}=    Evaluate    ${response.elapsed.total_seconds()} * 1000
${is_valid}=    Evaluate    len("${name}") > 0
```

### Q48: How do you continue on failure?
```robot
Run Keyword And Continue On Failure    Should Be Equal    ${a}    ${b}
```

### Q49: What is the difference between `Should Be Equal` and `Should Be Equal As Strings`?
- `Should Be Equal` — type-sensitive (42 ≠ "42")
- `Should Be Equal As Strings` — converts both to string first ("42" == "42")
- `Should Be Equal As Integers` — converts both to integer (42 == 42)

### Q50: How do you create a list/dictionary inline?
```robot
@{list}=    Create List    a    b    c
&{dict}=    Create Dictionary    key1=val1    key2=val2
```

### Q51: What is `Set Variable If`?
Conditionally sets a variable:
```robot
${status}=    Set Variable If    ${code} == 200    PASS    FAIL
```

### Q52: How do you run only failed tests from a previous run?
```bash
robot --rerunfailed results/output.xml --outputdir rerun tests/
rebot --merge results/output.xml rerun/output.xml
```

---

> [!TIP]
> **Interview Strategy**: Focus on explaining concepts with **real examples**. Interviewers love candidates who can explain *why* they chose a particular approach, not just *how* to do it. Practice by running the demo project and modifying tests!
