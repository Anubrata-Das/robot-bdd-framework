*** Settings ***
Documentation     Common resource file with shared settings, variables, and keywords
...               This file is imported by all test suites for consistency.
...               Uses JSONPlaceholder API: https://jsonplaceholder.typicode.com
...
...               Enterprise Features:
...               - Environment-aware configuration (dev/staging/prod/local)
...               - Python library integration for data generation & validation
...               - Configurable timeouts, retries, and logging

Library           RequestsLibrary
Library           Collections
Library           JSONLibrary
Library           String
Library           OperatingSystem
Library           ../libraries/data_generator.py
Library           ../libraries/json_validator.py
Library           ../libraries/response_handler.py
Library           ../libraries/retry_handler.py
Variables         variables.py

*** Variables ***
# Headers
&{COMMON_HEADERS}       Content-Type=application/json    Accept=application/json

# Timeouts (loaded from config via variables.py)
${REQUEST_TIMEOUT}      30

*** Keywords ***
Create API Session
    [Documentation]    Creates a session to the JSONPlaceholder API
    [Arguments]    ${alias}=api    ${url}=${BASE_URL}
    Create Session    ${alias}    ${url}    headers=${COMMON_HEADERS}    verify=${True}    timeout=${REQUEST_TIMEOUT}

Create API Session For Environment
    [Documentation]    Creates a session using environment-specific configuration
    ...                Reads base URL and timeout from the loaded config
    [Arguments]    ${alias}=api
    Create Session    ${alias}    ${BASE_URL}    headers=${COMMON_HEADERS}    verify=${True}    timeout=${REQUEST_TIMEOUT}
    Log    Session created for environment: ${ENV} → ${BASE_URL}    console=True

Verify Response Status
    [Documentation]    Validates that the response status code matches the expected value
    [Arguments]    ${response}    ${expected_status}
    Should Be Equal As Integers    ${response.status_code}    ${expected_status}
    ...    msg=Expected status ${expected_status} but got ${response.status_code}

Verify Response Contains Key
    [Documentation]    Validates that the JSON response contains a specific key
    [Arguments]    ${response_json}    ${key}
    Dictionary Should Contain Key    ${response_json}    ${key}

Verify Response Key Value
    [Documentation]    Validates that a key in the JSON response has the expected value
    [Arguments]    ${response_json}    ${key}    ${expected_value}
    ${actual_value}=    Get From Dictionary    ${response_json}    ${key}
    Should Be Equal As Strings    ${actual_value}    ${expected_value}

Get JSON Value
    [Documentation]    Extracts a value from a dictionary by key
    [Arguments]    ${dict}    ${key}
    ${value}=    Get From Dictionary    ${dict}    ${key}
    RETURN    ${value}

Log Response Details
    [Documentation]    Logs the response status code, headers, and body for debugging
    [Arguments]    ${response}
    Log    Status Code: ${response.status_code}    console=True
    Log    Headers: ${response.headers}    console=True
    Log    Body: ${response.text}    console=True

Verify Response Time Is Acceptable
    [Documentation]    Checks that the response time is within acceptable limits
    [Arguments]    ${response}    ${max_time_ms}=5000
    ${elapsed}=    Evaluate    ${response.elapsed.total_seconds()} * 1000
    Should Be True    ${elapsed} < ${max_time_ms}
    ...    msg=Response took ${elapsed}ms which exceeds the ${max_time_ms}ms limit

Skip If Production
    [Documentation]    Skips destructive tests when running against production
    IF    '${ENV}' == 'prod'
        Skip    Skipping destructive test in production environment
    END

Log Environment Info
    [Documentation]    Logs the current environment configuration
    Log    Environment: ${ENV}    console=True
    Log    Base URL: ${BASE_URL}    console=True
    Log    Timeout: ${REQUEST_TIMEOUT}s    console=True
