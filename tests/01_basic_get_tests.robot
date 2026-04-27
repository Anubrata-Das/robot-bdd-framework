*** Settings ***
Documentation     Suite 01: Basic GET Request Tests
...               Covers: GET requests, status code validation, JSON parsing,
...               query parameters, response headers, and response time checks.
...
...               API Under Test: https://jsonplaceholder.typicode.com

Resource          ../resources/common.resource
Resource          ../resources/api_keywords.resource

Suite Setup       Create API Session
Suite Teardown    Delete All Sessions

*** Test Cases ***
# ============================================================================
# BASIC GET REQUESTS
# ============================================================================

Get List Of All Posts
    [Documentation]    Verify that GET /posts returns a 200 status
    ...                and the response contains 100 posts (JSONPlaceholder default)
    [Tags]    smoke    get    posts
    ${response}=    Get All Posts
    Verify Response Status    ${response}    200
    ${posts}=    Set Variable    ${response.json()}
    ${count}=    Get Length    ${posts}
    Should Be Equal As Integers    ${count}    100
    Log    Total posts returned: ${count}    console=True

Get Single Post By ID
    [Documentation]    Verify fetching a single post returns correct data
    [Tags]    smoke    get    posts
    ${response}=    Get Single Post    1
    Verify Response Status    ${response}    200
    ${json}=    Set Variable    ${response.json()}
    Validate Post Object    ${json}
    Should Be Equal As Integers    ${json}[id]    1
    Should Be Equal As Integers    ${json}[userId]    1
    Log    Post title: ${json}[title]    console=True

Get Post That Does Not Exist
    [Documentation]    Verify that fetching a non-existent post returns 404
    [Tags]    negative    get    posts
    ${response}=    Get Single Post    9999
    Verify Response Status    ${response}    404

Get All Users
    [Documentation]    Verify that GET /users returns all 10 users
    [Tags]    smoke    get    users
    ${response}=    Get All Users
    Verify Response Status    ${response}    200
    ${users}=    Set Variable    ${response.json()}
    ${count}=    Get Length    ${users}
    Should Be Equal As Integers    ${count}    10

Get Single User By ID
    [Documentation]    Verify fetching user 1 returns Leanne Graham
    [Tags]    smoke    get    users
    ${response}=    Get Single User    1
    Verify Response Status    ${response}    200
    ${json}=    Set Variable    ${response.json()}
    Validate User Object    ${json}
    Should Be Equal As Strings    ${json}[name]    Leanne Graham
    Should Be Equal As Strings    ${json}[email]    Sincere@april.biz

# ============================================================================
# QUERY PARAMETERS (FILTERING)
# ============================================================================

Filter Posts By User ID
    [Documentation]    Verify GET /posts?userId=1 returns only user 1's posts
    [Tags]    get    filter    query-params
    ${response}=    Get Posts By User    1
    Verify Response Status    ${response}    200
    ${posts}=    Set Variable    ${response.json()}
    ${count}=    Get Length    ${posts}
    Should Be Equal As Integers    ${count}    10
    # Verify all posts belong to userId 1
    FOR    ${post}    IN    @{posts}
        Should Be Equal As Integers    ${post}[userId]    1
    END

Get Comments For A Specific Post
    [Documentation]    Verify GET /comments?postId=1 returns comments for post 1
    [Tags]    get    filter    query-params
    ${response}=    Get Comments For Post    1
    Verify Response Status    ${response}    200
    ${comments}=    Set Variable    ${response.json()}
    ${count}=    Get Length    ${comments}
    Should Be Equal As Integers    ${count}    5
    FOR    ${comment}    IN    @{comments}
        Should Be Equal As Integers    ${comment}[postId]    1
        Validate Comment Object    ${comment}
    END

# ============================================================================
# RESPONSE HEADERS & PERFORMANCE
# ============================================================================

Verify Response Content Type Header
    [Documentation]    Verify that response contains correct Content-Type header
    [Tags]    get    headers
    ${response}=    GET On Session    api    /posts
    Dictionary Should Contain Key    ${response.headers}    Content-Type
    Should Contain    ${response.headers}[Content-Type]    application/json

Verify Response Time Is Under 5 Seconds
    [Documentation]    Verify API responds within acceptable time limits
    [Tags]    get    performance
    ${response}=    GET On Session    api    /posts/1
    Verify Response Time Is Acceptable    ${response}    5000

# ============================================================================
# NESTED JSON VALIDATION
# ============================================================================

Verify User Has Nested Address Object
    [Documentation]    Verify that user response contains nested address with geo coords
    [Tags]    get    users    nested-json
    ${response}=    Get Single User    1
    ${json}=    Set Variable    ${response.json()}
    # Validate nested address
    Dictionary Should Contain Key    ${json}[address]    street
    Dictionary Should Contain Key    ${json}[address]    suite
    Dictionary Should Contain Key    ${json}[address]    city
    Dictionary Should Contain Key    ${json}[address]    zipcode
    # Validate deeply nested geo object
    Dictionary Should Contain Key    ${json}[address][geo]    lat
    Dictionary Should Contain Key    ${json}[address][geo]    lng
    Log    User lives in: ${json}[address][city]    console=True

Verify User Has Nested Company Object
    [Documentation]    Verify that user response contains company information
    [Tags]    get    users    nested-json
    ${response}=    Get Single User    1
    ${json}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json}[company]    name
    Dictionary Should Contain Key    ${json}[company]    catchPhrase
    Dictionary Should Contain Key    ${json}[company]    bs
    Log    Company: ${json}[company][name]    console=True
