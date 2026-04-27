*** Settings ***
Documentation     Suite 04: Authentication & Header Tests
...               Covers: Custom headers, authorization patterns, bearer tokens,
...               API key patterns, and header validation concepts.
...
...               Note: JSONPlaceholder doesn't enforce auth, but these tests
...               demonstrate the PATTERNS you'd use with a real authenticated API.
...               This is what interviewers want to see — you understand the concepts!

Resource          ../resources/common.resource
Resource          ../resources/api_keywords.resource

Suite Setup       Create API Session
Suite Teardown    Delete All Sessions

*** Variables ***
${MOCK_TOKEN}         eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.mock_token_for_demo
${MOCK_API_KEY}       ak_test_1234567890abcdef

*** Test Cases ***
# ============================================================================
# CUSTOM HEADERS DEMONSTRATION
# ============================================================================

Send Request With Custom Headers
    [Documentation]    Demonstrates sending custom headers with a request.
    ...                In a real API, headers like Authorization are enforced.
    [Tags]    smoke    headers    auth
    &{custom_headers}=    Create Dictionary
    ...    Authorization=Bearer ${MOCK_TOKEN}
    ...    X-Custom-Header=CustomValue
    ...    Accept-Language=en-US
    ${response}=    GET On Session    api    /posts/1    headers=${custom_headers}
    Verify Response Status    ${response}    200
    Log    Request succeeded with custom headers    console=True

Send Request With Bearer Token Pattern
    [Documentation]    Demonstrates Bearer token authorization pattern:
    ...                1. Login to get a token (simulated)
    ...                2. Use the token in subsequent requests
    [Tags]    smoke    auth    bearer-token
    # Step 1: Simulate getting a token (in real API, you'd POST to /login)
    ${token}=    Set Variable    ${MOCK_TOKEN}
    Log    Step 1 - Obtained token: ${token}    console=True

    # Step 2: Use token in the Authorization header
    &{auth_headers}=    Create Dictionary    Authorization=Bearer ${token}
    ${response}=    GET On Session    api    /users/1    headers=${auth_headers}
    Verify Response Status    ${response}    200

    # Step 3: Use same token for another endpoint
    ${response2}=    GET On Session    api    /posts    headers=${auth_headers}
    Verify Response Status    ${response2}    200
    Log    Step 3 - Token reused successfully across endpoints    console=True

Send Request With API Key Pattern
    [Documentation]    Demonstrates API key authentication pattern
    ...                API keys are typically passed in a custom header like X-API-Key
    [Tags]    auth    api-key
    &{api_key_headers}=    Create Dictionary    X-API-Key=${MOCK_API_KEY}
    ${response}=    GET On Session    api    /posts/1    headers=${api_key_headers}
    Verify Response Status    ${response}    200
    Log    Request with API key succeeded    console=True

# ============================================================================
# HEADER VALIDATION ON RESPONSES
# ============================================================================

Validate Response Headers
    [Documentation]    Verify the API returns expected response headers
    [Tags]    headers    validation
    ${response}=    GET On Session    api    /posts
    # Check Content-Type
    Dictionary Should Contain Key    ${response.headers}    Content-Type
    Should Contain    ${response.headers}[Content-Type]    application/json
    # Check other common headers
    Dictionary Should Contain Key    ${response.headers}    Cache-Control
    Log    Content-Type: ${response.headers}[Content-Type]    console=True

Validate Content Type For POST Response
    [Documentation]    Verify POST response also returns JSON content type
    [Tags]    headers    validation    post
    ${response}=    Create New Post    Header Test    Testing response headers    1
    Dictionary Should Contain Key    ${response.headers}    Content-Type
    Should Contain    ${response.headers}[Content-Type]    application/json

# ============================================================================
# AUTH FLOW SIMULATION (Complete Pattern)
# ============================================================================

End To End Auth Flow Pattern
    [Documentation]    Demonstrates a complete authentication flow:
    ...                1. Register/Login to get a token
    ...                2. Store the token
    ...                3. Use token for authenticated CRUD operations
    ...                4. This pattern applies to ANY API with auth!
    [Tags]    e2e    auth    flow    educational
    # ---- Step 1: Simulate Registration ----
    # In a real API: POST /register with email + password → token
    ${reg_token}=    Set Variable    reg_token_abc123
    Log    Step 1 - Registration token: ${reg_token}    console=True

    # ---- Step 2: Simulate Login ----
    # In a real API: POST /login with email + password → token
    ${login_token}=    Set Variable    login_token_xyz789
    Log    Step 2 - Login token: ${login_token}    console=True

    # ---- Step 3: Use Token for GET ----
    &{auth_headers}=    Create Dictionary    Authorization=Bearer ${login_token}
    ${get_resp}=    GET On Session    api    /users/1    headers=${auth_headers}
    Verify Response Status    ${get_resp}    200
    Log    Step 3 - Authenticated GET succeeded    console=True

    # ---- Step 4: Use Token for POST ----
    ${body}=    Create Dictionary    title=Auth Post    body=Created with auth    userId=${1}
    ${post_resp}=    POST On Session    api    /posts    json=${body}    headers=${auth_headers}    expected_status=201
    Verify Response Status    ${post_resp}    201
    Log    Step 4 - Authenticated POST succeeded    console=True

    # ---- Step 5: Use Token for DELETE ----
    ${del_resp}=    DELETE On Session    api    /posts/1    headers=${auth_headers}    expected_status=200
    Verify Response Status    ${del_resp}    200
    Log    Step 5 - Authenticated DELETE succeeded    console=True

# ============================================================================
# STORING TOKENS ACROSS TESTS (Suite Variable Pattern)
# ============================================================================

Store Token As Suite Variable
    [Documentation]    Demonstrates storing auth token as suite variable
    ...                so all subsequent tests can use it.
    ...                This is the recommended pattern for auth across tests!
    [Tags]    auth    pattern    educational
    # Simulate getting a token
    ${token}=    Set Variable    suite_token_demo_123
    Set Suite Variable    ${SUITE_AUTH_TOKEN}    ${token}
    Log    Stored token as suite variable: ${SUITE_AUTH_TOKEN}    console=True

Use Stored Token From Previous Test
    [Documentation]    Uses the token stored by the previous test
    ...                Demonstrates cross-test variable sharing
    [Tags]    auth    pattern
    &{headers}=    Create Dictionary    Authorization=Bearer ${SUITE_AUTH_TOKEN}
    ${response}=    GET On Session    api    /posts/1    headers=${headers}
    Verify Response Status    ${response}    200
    Log    Used suite token: ${SUITE_AUTH_TOKEN}    console=True

# ============================================================================
# ENVIRONMENT-BASED AUTH CONFIG
# ============================================================================

Load Auth Config From Environment
    [Documentation]    Demonstrates loading auth configuration from env variables.
    ...                Best practice: Never hardcode secrets in test files!
    [Tags]    auth    config    best-practice
    # Get token from env (with fallback default for demo)
    ${env_token}=    Get Environment Variable    API_TOKEN    default=env_default_token
    ${env_api_key}=    Get Environment Variable    API_KEY    default=env_default_key
    Log    Token from env: ${env_token}    console=True
    Log    API Key from env: ${env_api_key}    console=True
    # Use env values in headers
    &{headers}=    Create Dictionary
    ...    Authorization=Bearer ${env_token}
    ...    X-API-Key=${env_api_key}
    ${response}=    GET On Session    api    /posts/1    headers=${headers}
    Verify Response Status    ${response}    200
