*** Settings ***
Documentation     Test Suite Initialization
...               Configures the test environment and logs configuration summary.
...               This __init__.robot runs before any test suite in the tests/ directory.

Library           OperatingSystem
Variables         ../resources/variables.py

Suite Setup       Log Suite Configuration

*** Keywords ***
Log Suite Configuration
    [Documentation]    Logs the environment configuration at suite startup
    Log To Console    ======================================
    Log To Console    ENVIRONMENT: ${ENV}
    Log To Console    BASE URL: ${BASE_URL}
    Log To Console    TIMEOUT: ${REQUEST_TIMEOUT}s
    Log To Console    ======================================
