# 📘 Robot Framework API Testing — Complete Study Guide

> **Purpose**: Comprehensive reference for interview preparation on Robot Framework API testing.
> **Level**: Beginner to Advanced | **Estimated Study Time**: 4-6 hours

---

## Table of Contents

1. [Robot Framework Fundamentals](#1-robot-framework-fundamentals)
2. [API Testing Library — RequestsLibrary](#2-api-testing-library--requestslibrary)
3. [Test File Structure](#3-test-file-structure)
4. [HTTP Methods in Detail](#4-http-methods-in-detail)
5. [Request & Response Handling](#5-request--response-handling)
6. [Assertions & Validations](#6-assertions--validations)
7. [Variables & Data Types](#7-variables--data-types)
8. [Resource Files & Keywords](#8-resource-files--keywords)
9. [Data-Driven Testing](#9-data-driven-testing)
10. [Authentication Testing](#10-authentication-testing)
11. [Advanced Concepts](#11-advanced-concepts)
12. [Best Practices](#12-best-practices)
13. [Command Line Execution](#13-command-line-execution)
14. [Common Libraries](#14-common-libraries)
15. [Quick Reference Cheat Sheet](#15-quick-reference-cheat-sheet)

---

## 1. Robot Framework Fundamentals

### What is Robot Framework?
Robot Framework is an **open-source**, **keyword-driven** automation framework written in Python. It uses a **tabular syntax** (spaces/tabs) to define test cases in a human-readable format.

### Key Characteristics
| Feature | Description |
|---------|-------------|
| **Language** | Written in Python, tests written in `.robot` files |
| **Syntax** | Keyword-driven, tabular (separated by 2+ spaces) |
| **Architecture** | Modular — uses external libraries for capabilities |
| **Reports** | Auto-generates HTML reports and logs |
| **Extensibility** | Custom keywords in Python or Robot syntax |
| **License** | Apache 2.0 (free & open source) |

### Architecture

```
┌──────────────────────────────────┐
│         Test Cases (.robot)      │  ← You write these
├──────────────────────────────────┤
│     Keywords (Built-in + Custom) │  ← Reusable actions
├──────────────────────────────────┤
│    Libraries (Python packages)   │  ← RequestsLibrary, Collections, etc.
├──────────────────────────────────┤
│        Robot Framework Core      │  ← Execution engine
├──────────────────────────────────┤
│          Python Runtime          │  ← Underlying runtime
└──────────────────────────────────┘
```

### Four Sections of a `.robot` File

```robot
*** Settings ***       # Imports, setup/teardown configuration
*** Variables ***      # Variable definitions
*** Test Cases ***     # Actual test cases
*** Keywords ***       # Custom keyword definitions
```

> [!IMPORTANT]
> Sections are separated by `*** Section Name ***` headers. The separator between keyword name and arguments is **2 or more spaces** (not a single space).

---

## 2. API Testing Library — RequestsLibrary

### What is RequestsLibrary?
`RequestsLibrary` is a Robot Framework wrapper around Python's popular `requests` library. It provides keywords for making HTTP requests.

### Installation
```bash
pip install robotframework-requests
```

### Session-Based Architecture
RequestsLibrary uses **sessions** — you create a session once and reuse it for multiple requests:

```robot
*** Settings ***
Library    RequestsLibrary

*** Test Cases ***
Example Test
    # Create a session (done once, usually in Suite Setup)
    Create Session    myapi    https://api.example.com    verify=${True}

    # Use the session for requests
    ${response}=    GET On Session    myapi    /users
    ${response}=    POST On Session   myapi    /users    json=${body}
```

### Why Sessions?
- **Connection reuse** — TCP connections are reused (faster)
- **Shared headers** — Set common headers once
- **Cookie persistence** — Cookies carry across requests
- **Base URL** — Only specify the path, not the full URL each time

---

## 3. Test File Structure

### Complete Example

```robot
*** Settings ***
Documentation     Description of what this test suite covers
Library           RequestsLibrary        # HTTP request library
Library           Collections            # Dict/List operations
Library           JSONLibrary            # JSONPath queries
Resource          ../resources/common.resource    # Shared keywords
Variables         ../resources/variables.py       # Python variables

Suite Setup       Create API Session     # Runs once before all tests
Suite Teardown    Delete All Sessions    # Runs once after all tests
Test Setup        Log    Starting test   # Runs before each test
Test Teardown     Log    Test finished   # Runs after each test

*** Variables ***
${BASE_URL}       https://reqres.in
&{HEADERS}        Content-Type=application/json

*** Test Cases ***
My First API Test
    [Documentation]    Describes this specific test
    [Tags]    smoke    get
    ${response}=    GET On Session    alias    /endpoint
    Should Be Equal As Integers    ${response.status_code}    200

*** Keywords ***
My Custom Keyword
    [Documentation]    Describes what this keyword does
    [Arguments]    ${arg1}    ${arg2}
    Log    Doing something with ${arg1} and ${arg2}
    RETURN    ${result}
```

### Setup/Teardown Hierarchy

```
Suite Setup     → Runs ONCE before the first test in the suite
  Test Setup    → Runs before EACH test case
    Test Case   → The actual test
  Test Teardown → Runs after EACH test case (even on failure)
Suite Teardown  → Runs ONCE after the last test in the suite
```

---

## 4. HTTP Methods in Detail

### GET — Retrieve Data

```robot
# Simple GET
${response}=    GET On Session    alias    /api/users

# GET with query parameters
${params}=    Create Dictionary    page=2    per_page=5
${response}=    GET On Session    alias    /api/users    params=${params}

# GET with custom headers
&{headers}=    Create Dictionary    Authorization=Bearer mytoken
${response}=    GET On Session    alias    /api/users    headers=${headers}

# GET allowing any status (for negative testing)
${response}=    GET On Session    alias    /api/users/999    expected_status=any
```

### POST — Create Data

```robot
# POST with JSON body
${body}=    Create Dictionary    name=John    job=Tester
${response}=    POST On Session    alias    /api/users    json=${body}

# POST expecting specific status
${response}=    POST On Session    alias    /api/users    json=${body}    expected_status=201
```

### PUT — Full Update

```robot
# PUT replaces the ENTIRE resource
${body}=    Create Dictionary    name=Updated    job=New Job
${response}=    PUT On Session    alias    /api/users/2    json=${body}
```

### PATCH — Partial Update

```robot
# PATCH updates ONLY specified fields
${body}=    Create Dictionary    job=Senior Tester
${response}=    PATCH On Session    alias    /api/users/2    json=${body}
```

### DELETE — Remove Data

```robot
# DELETE a resource
${response}=    DELETE On Session    alias    /api/users/2    expected_status=204
```

### PUT vs PATCH — Key Interview Topic!

| Aspect | PUT | PATCH |
|--------|-----|-------|
| **Type** | Full replacement | Partial update |
| **Body** | All fields required | Only changed fields |
| **Idempotent** | Yes | Not guaranteed |
| **If field missing** | Set to null/default | Left unchanged |
| **Use case** | Replace entire resource | Update specific fields |

---

## 5. Request & Response Handling

### Response Object Properties

```robot
${response}=    GET On Session    alias    /api/users

# Status code (integer)
Log    ${response.status_code}         # 200

# Response body as text (string)
Log    ${response.text}                # '{"page":1,...}'

# Response body as JSON (dictionary)
${json}=    Set Variable    ${response.json()}

# Response headers (dictionary)
Log    ${response.headers}
Log    ${response.headers}[Content-Type]

# Response time
Log    ${response.elapsed.total_seconds()}

# Response cookies
Log    ${response.cookies}
```

### Accessing JSON Data

```robot
${response}=    GET On Session    alias    /api/users/2
${json}=    Set Variable    ${response.json()}

# Access top-level key
${data}=    Get From Dictionary    ${json}    data

# Access nested value (Python-style)
Log    ${json}[data][first_name]       # Direct access
Log    ${data}[email]                   # From extracted dict

# Using JSONLibrary for JSONPath
${values}=    Get Value From Json    ${json}    $.data.email
${email}=     Set Variable    ${values}[0]
```

### Building Request Bodies

```robot
# Method 1: Create Dictionary
${body}=    Create Dictionary    name=John    job=Tester

# Method 2: Nested dictionary
${address}=    Create Dictionary    city=NYC    zip=10001
${body}=    Create Dictionary    name=John    address=${address}

# Method 3: From Python variables file
# In variables.py: VALID_USER = {"name": "John", "job": "Tester"}
${response}=    POST On Session    alias    /api/users    json=${VALID_USER}
```

---

## 6. Assertions & Validations

### Status Code Validation

```robot
# Exact match
Should Be Equal As Integers    ${response.status_code}    200

# Using expected_status parameter (built into RequestsLibrary)
${response}=    GET On Session    alias    /endpoint    expected_status=200

# Allow any status (for negative tests)
${response}=    GET On Session    alias    /endpoint    expected_status=any
```

### Body/JSON Validation

```robot
${json}=    Set Variable    ${response.json()}

# Key exists
Dictionary Should Contain Key    ${json}    data

# Key-value match
Should Be Equal As Strings    ${json}[name]    John

# Contains text
Should Contain    ${response.text}    success

# Numeric comparison
Should Be Equal As Integers    ${json}[id]    42
Should Be True    ${json}[total] > 0

# List length
${data}=    Get From Dictionary    ${json}    data
${length}=    Get Length    ${data}
Should Be True    ${length} > 0

# Not empty
Should Not Be Empty    ${json}[token]
```

### Header Validation

```robot
Dictionary Should Contain Key    ${response.headers}    Content-Type
Should Contain    ${response.headers}[Content-Type]    application/json
```

### Performance Validation

```robot
${elapsed_ms}=    Evaluate    ${response.elapsed.total_seconds()} * 1000
Should Be True    ${elapsed_ms} < 3000    msg=Response too slow: ${elapsed_ms}ms
```

---

## 7. Variables & Data Types

### Variable Types

| Syntax | Type | Example |
|--------|------|---------|
| `${var}` | Scalar (string, number, object) | `${name}=    Set Variable    John` |
| `@{var}` | List | `@{list}=    Create List    a    b    c` |
| `&{var}` | Dictionary | `&{dict}=    Create Dictionary    key=value` |
| `%{var}` | Environment variable | `%{HOME}`, `%{PATH}` |

### Variable Scopes

```robot
*** Variables ***
${GLOBAL_VAR}    I am global to this file

*** Test Cases ***
Scope Example
    ${local_var}=    Set Variable    I am local to this test
    Set Suite Variable    ${SUITE_VAR}    I am available to all tests in suite
    Set Global Variable    ${GLOBAL_VAR}    I am available everywhere
    Set Test Variable     ${TEST_VAR}      I am available in this test only
```

### Python Variables File (variables.py)

```python
# variables.py
BASE_URL = "https://reqres.in"
API_BASE = f"{BASE_URL}/api"

VALID_USER = {
    "name": "John Doe",
    "job": "QA Engineer"
}

EXPECTED_STATUS_OK = 200
EXPECTED_STATUS_CREATED = 201
```

```robot
*** Settings ***
Variables    variables.py

*** Test Cases ***
Use Python Variables
    Log    ${BASE_URL}                    # https://reqres.in
    Log    ${VALID_USER}[name]            # John Doe
    Log    ${EXPECTED_STATUS_OK}          # 200
```

---

## 8. Resource Files & Keywords

### Resource File (`.resource`)
Reusable collections of keywords, variables, and settings:

```robot
*** Settings ***
Library    RequestsLibrary
Library    Collections

*** Variables ***
&{COMMON_HEADERS}    Content-Type=application/json

*** Keywords ***
Create API Session
    [Documentation]    Creates a reusable API session
    Create Session    api    https://reqres.in    headers=${COMMON_HEADERS}

Get User By ID
    [Documentation]    Fetches a single user
    [Arguments]    ${user_id}
    ${response}=    GET On Session    api    /api/users/${user_id}
    RETURN    ${response}
```

### Using Resources in Tests

```robot
*** Settings ***
Resource    ../resources/common.resource

*** Test Cases ***
Use Shared Keyword
    Create API Session                    # From resource file
    ${response}=    Get User By ID    2   # From resource file
```

### Custom Keywords — Best Practices

```robot
My Keyword
    [Documentation]    Always document keywords!
    [Arguments]    ${required_arg}    ${optional_arg}=default_value
    # Use descriptive names (verb + noun)
    Log    Processing ${required_arg}
    RETURN    ${result}
```

> [!TIP]
> **Keyword Naming**: Use **verb + noun** pattern (e.g., `Create User`, `Verify Response Status`, `Get Auth Token`). This reads like natural English, which is Robot Framework's core philosophy.

---

## 9. Data-Driven Testing

### Method 1: Test Templates

```robot
*** Test Cases ***
Create QA Engineer
    [Template]    Create And Verify User
    Alice    QA Engineer       201

Create Developer
    [Template]    Create And Verify User
    Bob      Developer         201

*** Keywords ***
Create And Verify User
    [Arguments]    ${name}    ${job}    ${expected_status}
    ${body}=    Create Dictionary    name=${name}    job=${job}
    ${response}=    POST On Session    alias    /api/users    json=${body}
    ...    expected_status=${expected_status}
    Should Be Equal As Strings    ${response.json()}[name]    ${name}
```

### Method 2: FOR Loops

```robot
*** Test Cases ***
Create Multiple Users
    @{users}=    Create List    Alice    Bob    Carol
    FOR    ${user}    IN    @{users}
        ${response}=    POST On Session    alias    /api/users
        ...    json={"name": "${user}", "job": "Tester"}
        ...    expected_status=201
    END
```

### Method 3: FOR IN ZIP (Parallel Lists)

```robot
*** Test Cases ***
Create Users From Parallel Lists
    @{names}=    Create List    Alice    Bob    Carol
    @{jobs}=     Create List    QA       Dev    DevOps
    FOR    ${name}    ${job}    IN ZIP    ${names}    ${jobs}
        Create New User    ${name}    ${job}
    END
```

### Method 4: DataDriver Library (External CSV/Excel)

```robot
*** Settings ***
Library    DataDriver    file=data/users.csv    dialect=unix
Test Template    Create And Verify User

*** Test Cases ***
Create User ${name} as ${job}    # Test name template
    # Arguments come from CSV columns automatically
```

---

## 10. Authentication Testing

### Testing Register & Login Flows

```robot
Register User Successfully
    ${body}=    Create Dictionary    email=user@test.com    password=pass123
    ${response}=    POST On Session    api    /api/register    json=${body}
    Should Be Equal As Integers    ${response.status_code}    200
    Dictionary Should Contain Key    ${response.json()}    token

Login And Use Token
    # Step 1: Login
    ${login_body}=    Create Dictionary    email=user@test.com    password=pass123
    ${login_resp}=    POST On Session    api    /api/login    json=${login_body}
    ${token}=    Set Variable    ${login_resp.json()}[token]

    # Step 2: Use token in subsequent requests
    &{auth_headers}=    Create Dictionary    Authorization=Bearer ${token}
    ${response}=    GET On Session    api    /api/users    headers=${auth_headers}
    Should Be Equal As Integers    ${response.status_code}    200
```

### Common Auth Test Scenarios

| Scenario | Expected |
|----------|----------|
| Valid credentials | 200 + token |
| Missing password | 400 + error message |
| Missing email | 400 + error message |
| Invalid email format | 400 + error message |
| Wrong password | 401/400 + error |
| Expired token | 401 Unauthorized |
| Missing token header | 401/403 |

---

## 11. Advanced Concepts

### Response Chaining

Using the output of one API call as input to the next:

```robot
Response Chaining Example
    # Step 1: Create a resource
    ${create_resp}=    POST On Session    api    /api/users    json=${body}
    ${user_id}=    Set Variable    ${create_resp.json()}[id]

    # Step 2: Use the ID from Step 1
    ${get_resp}=    GET On Session    api    /api/users/${user_id}

    # Step 3: Update using the same ID
    ${update_resp}=    PUT On Session    api    /api/users/${user_id}    json=${new_body}

    # Step 4: Delete
    ${delete_resp}=    DELETE On Session    api    /api/users/${user_id}
```

### JSONPath Queries (JSONLibrary)

```robot
Library    JSONLibrary

*** Test Cases ***
JSONPath Example
    ${response}=    GET On Session    api    /api/users
    ${json}=    Convert To Dictionary    ${response.json()}

    # Extract values using JSONPath
    ${emails}=    Get Value From Json    ${json}    $.data[*].email
    ${first_email}=    Get Value From Json    ${json}    $.data[0].email
    ${page}=    Get Value From Json    ${json}    $.page
```

### Common JSONPath Expressions

| JSONPath | Description |
|----------|-------------|
| `$.store.book[0].title` | First book's title |
| `$.store.book[*].author` | All authors |
| `$..author` | All authors (recursive) |
| `$.store.book[?(@.price<10)]` | Books cheaper than 10 |
| `$.data[0].email` | First user's email |
| `$.data[*].id` | All user IDs |

### Conditional Execution (IF/ELSE)

```robot
*** Test Cases ***
Conditional Test
    ${env}=    Get Environment Variable    TEST_ENV    default=staging
    IF    '${env}' == 'production'
        Skip    Skipping in production
    ELSE IF    '${env}' == 'staging'
        Log    Running in staging
    ELSE
        Log    Running in: ${env}
    END
```

### TRY/EXCEPT Error Handling

```robot
*** Test Cases ***
Handle API Errors Gracefully
    TRY
        ${response}=    GET On Session    api    /api/unknown-endpoint
    EXCEPT    *404*
        Log    Resource not found - expected
    EXCEPT    *500*
        Fail    Server error occurred
    FINALLY
        Log    Cleanup completed
    END
```

### WHILE Loops (Polling/Retry)

```robot
*** Test Cases ***
Poll Until Ready
    ${ready}=    Set Variable    ${False}
    ${attempts}=    Set Variable    0
    WHILE    not ${ready}    limit=10
        ${response}=    GET On Session    api    /api/status
        ${ready}=    Evaluate    ${response.json()}['status'] == 'ready'
        ${attempts}=    Evaluate    ${attempts} + 1
        Sleep    1s
    END
    Log    Ready after ${attempts} attempts
```

---

## 12. Best Practices

### ✅ Do's

| Practice | Example |
|----------|---------|
| **Use resource files** | Centralize keywords in `.resource` files |
| **Document everything** | `[Documentation]` on every test and keyword |
| **Tag tests** | `[Tags]    smoke    get    regression` |
| **Use variables for URLs** | `${BASE_URL}` not hardcoded strings |
| **Validate status codes** | Always check `response.status_code` |
| **Use meaningful names** | `Verify User Creation Returns 201` not `Test1` |
| **Separate test data** | Use `variables.py` or CSV files |
| **Use Suite Setup** | Create sessions once, not per test |
| **Clean up in teardowns** | Delete created resources |
| **Log important values** | `Log    Created ID: ${id}    console=True` |

### ❌ Don'ts

| Anti-Pattern | Why |
|--------------|-----|
| Hardcoded URLs in tests | Makes maintenance difficult |
| No documentation | Tests become unreadable |
| Skipping status validation | Misses failures silently |
| One giant test file | Hard to organize and run selectively |
| Sleep instead of proper wait | Flaky and slow |
| Ignoring test independence | Tests should not depend on execution order |
| Mixing UI and API tests | Keep them in separate suites |

### Project Structure Pattern

```
project/
├── tests/              # Test suites organized by feature
│   ├── users/
│   ├── auth/
│   └── orders/
├── resources/          # Shared keywords and variables
│   ├── common.resource
│   ├── api_keywords.resource
│   └── variables.py
├── data/               # Test data files
│   ├── test_data.json
│   └── users.csv
├── libraries/          # Custom Python libraries
│   └── CustomLibrary.py
├── results/            # Generated reports (gitignored)
├── requirements.txt
└── README.md
```

---

## 13. Command Line Execution

### Essential Commands

```bash
# Run all tests
robot tests/

# Run specific suite
robot tests/01_basic_get_tests.robot

# Run by tag
robot --include smoke tests/
robot --exclude slow tests/
robot --include smoke --exclude wip tests/

# Run specific test by name
robot --test "Get List Of Users" tests/

# Wildcard test name
robot --test "Get*" tests/

# Output directory
robot --outputdir results tests/

# Set variables from CLI
robot --variable BASE_URL:https://staging-api.com tests/

# Set log level
robot --loglevel DEBUG tests/
robot --loglevel TRACE tests/    # Maximum detail

# Dry run (validate syntax without executing)
robot --dryrun tests/

# Re-run failed tests
robot --rerunfailed results/output.xml --outputdir rerun tests/

# Merge results
rebot --merge results/output.xml rerun/output.xml
```

### Log Levels

| Level | Description |
|-------|-------------|
| `TRACE` | Most detailed, includes library internals |
| `DEBUG` | Debugging info |
| `INFO` | Default level, normal information |
| `WARN` | Warnings |
| `ERROR` | Errors only |
| `NONE` | No logging |

---

## 14. Common Libraries

| Library | Purpose | Install |
|---------|---------|---------|
| **RequestsLibrary** | HTTP requests | `pip install robotframework-requests` |
| **Collections** | List/Dict operations | Built-in |
| **String** | String manipulation | Built-in |
| **JSONLibrary** | JSONPath queries | `pip install robotframework-jsonlibrary` |
| **OperatingSystem** | File/env operations | Built-in |
| **DateTime** | Date/time handling | Built-in |
| **BuiltIn** | Core keywords | Built-in |
| **DataDriver** | Data-driven from CSV/Excel | `pip install robotframework-datadriver` |
| **FakerLibrary** | Generate fake test data | `pip install robotframework-faker` |
| **DatabaseLibrary** | Database operations | `pip install robotframework-databaselibrary` |

---

## 15. Quick Reference Cheat Sheet

### Session Keywords

```robot
Create Session       alias    url    headers=&{h}    verify=${True}
Delete All Sessions
```

### Request Keywords

```robot
GET On Session       alias    uri    params=${p}    headers=${h}    expected_status=200
POST On Session      alias    uri    json=${body}   headers=${h}    expected_status=201
PUT On Session       alias    uri    json=${body}   headers=${h}    expected_status=200
PATCH On Session     alias    uri    json=${body}   headers=${h}    expected_status=200
DELETE On Session    alias    uri    headers=${h}    expected_status=204
```

### Response Access

```robot
${response.status_code}          # 200
${response.text}                 # Raw body text
${response.json()}               # Parsed JSON (dict)
${response.headers}              # Response headers
${response.elapsed}              # Time taken
${response.cookies}              # Cookies
```

### Common Assertions

```robot
Should Be Equal As Integers    ${actual}    ${expected}
Should Be Equal As Strings     ${actual}    ${expected}
Should Be True                 ${condition}
Should Contain                 ${string}    ${substring}
Should Not Be Empty            ${value}
Should Start With              ${string}    ${prefix}
Dictionary Should Contain Key  ${dict}    ${key}
List Should Contain Value      ${list}    ${value}
Length Should Be               ${list}    ${expected_length}
```

### Variable Creation

```robot
${scalar}=    Set Variable       hello
@{list}=      Create List        a    b    c
&{dict}=      Create Dictionary  key1=val1    key2=val2
```

### Control Flow

```robot
IF    ${condition}
    Keyword
ELSE IF    ${other_condition}
    Other Keyword
ELSE
    Default Keyword
END

FOR    ${item}    IN    @{list}
    Process    ${item}
END

TRY
    Risky Keyword
EXCEPT    *error pattern*
    Handle Error
END
```

---

> [!TIP]
> **Study Strategy**: Read through this guide once, then go through the demo project's test files sequentially (`01_` through `06_`). Each file builds on the previous concepts. Run the tests and experiment by modifying them!
