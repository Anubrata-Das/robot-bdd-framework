*** Settings ***
Documentation     BDD Test Suite Initialization
...               Configures the BDD feature test environment.

Library           OperatingSystem
Variables         ../../resources/variables.py

Suite Setup       Log BDD Suite Configuration

*** Keywords ***
Log BDD Suite Configuration
    [Documentation]    Logs the BDD suite startup info
    Log To Console    ======================================
    Log To Console    BDD FEATURE TESTS
    Log To Console    ENVIRONMENT: ${ENV}
    Log To Console    BASE URL: ${BASE_URL}
    Log To Console    ======================================
