*** Settings ***
Documentation     Suite 06: Advanced API Testing Concepts
...               Covers: Response chaining, JSON schema validation, JSONPath,
...               conditional logic, TRY/EXCEPT, environment config,
...               and aggregation across multiple endpoints.
...
...               API Under Test: https://jsonplaceholder.typicode.com

Library           RequestsLibrary
Library           Collections
Library           JSONLibrary
Library           String
Library           OperatingSystem
Resource          ../resources/common.resource
Resource          ../resources/api_keywords.resource

Suite Setup       Create API Session
Suite Teardown    Delete All Sessions

*** Test Cases ***
# ============================================================================
# RESPONSE CHAINING (Use output of one API as input to another)
# ============================================================================

Response Chaining - Create Then Retrieve
    [Documentation]    Demonstrates response chaining:
    ...                1. Create a post (POST) → get the ID
    ...                2. Use the ID to fetch a post (GET)
    ...                This is a critical concept in API testing!
    [Tags]    advanced    chaining    e2e
    # Step 1: Create a post
    ${create_response}=    Create New Post    Chained Post    Testing response chaining    1
    ${created_id}=    Set Variable    ${create_response.json()}[id]
    Log    Created post with ID: ${created_id}    console=True

    # Step 2: Fetch a post (using known ID since JSONPlaceholder is static)
    ${get_response}=    Get Single Post    1
    Verify Response Status    ${get_response}    200
    Log    Response chaining pattern demonstrated successfully    console=True

Response Chaining - Full CRUD Lifecycle
    [Documentation]    Complete CRUD lifecycle using response chaining:
    ...                CREATE → READ → UPDATE → DELETE
    [Tags]    advanced    chaining    crud    e2e
    # CREATE
    ${create_resp}=    Create New Post    CRUD Lifecycle Post    Testing full CRUD    1
    ${post_id}=    Set Variable    ${create_resp.json()}[id]
    Verify Response Status    ${create_resp}    201
    Log    1. CREATED post: ${post_id}    console=True

    # READ (using ID 1 since JSONPlaceholder is a mock)
    ${read_resp}=    Get Single Post    1
    Verify Response Status    ${read_resp}    200
    Log    2. READ post successfully    console=True

    # UPDATE
    ${update_resp}=    Update Post Via PUT    1    Updated CRUD Post    Updated body    1
    Verify Response Status    ${update_resp}    200
    Should Be Equal As Strings    ${update_resp.json()}[title]    Updated CRUD Post
    Log    3. UPDATED post successfully    console=True

    # DELETE
    ${delete_resp}=    Delete Post    1
    Verify Response Status    ${delete_resp}    200
    Log    4. DELETED post successfully    console=True

# ============================================================================
# JSON STRUCTURE & SCHEMA VALIDATION
# ============================================================================

Validate Post List JSON Structure
    [Documentation]    Validates the complete JSON structure of the posts list
    [Tags]    advanced    validation    schema
    ${response}=    Get All Posts
    Verify Response Status    ${response}    200
    ${posts}=    Set Variable    ${response.json()}

    # Validate it's a list
    ${count}=    Get Length    ${posts}
    Should Be Equal As Integers    ${count}    100

    # Validate each post has the required structure
    FOR    ${post}    IN    @{posts}
        Validate Post Object    ${post}
        # Validate data types and constraints
        Should Be True    ${post}[id] > 0    msg=Post ID should be positive
        Should Be True    ${post}[userId] > 0    msg=userId should be positive
        Should Not Be Empty    ${post}[title]    msg=Title should not be empty
        Should Not Be Empty    ${post}[body]    msg=Body should not be empty
    END

Validate User JSON Schema With Nested Objects
    [Documentation]    Validates deep nested structure of user response
    [Tags]    advanced    validation    schema
    ${response}=    Get Single User    1
    ${json}=    Set Variable    ${response.json()}

    # Top-level fields
    Validate User Object    ${json}

    # Nested address object
    Dictionary Should Contain Key    ${json}[address]    street
    Dictionary Should Contain Key    ${json}[address]    suite
    Dictionary Should Contain Key    ${json}[address]    city
    Dictionary Should Contain Key    ${json}[address]    zipcode
    Dictionary Should Contain Key    ${json}[address][geo]    lat
    Dictionary Should Contain Key    ${json}[address][geo]    lng

    # Nested company object
    Dictionary Should Contain Key    ${json}[company]    name
    Dictionary Should Contain Key    ${json}[company]    catchPhrase
    Dictionary Should Contain Key    ${json}[company]    bs

    # Validate email format
    Should Contain    ${json}[email]    @
    Log    Schema validation passed for user: ${json}[name]    console=True

# ============================================================================
# JSONPath QUERIES
# ============================================================================

Extract Values Using JSONPath
    [Documentation]    Demonstrates using JSONPath to query nested response data
    [Tags]    advanced    jsonpath
    ${response}=    Get Single User    1
    ${json}=    Convert To Dictionary    ${response.json()}

    # Extract nested values using JSONPath
    ${name_list}=    Get Value From Json    ${json}    $.name
    ${name}=    Set Variable    ${name_list}[0]
    Should Be Equal As Strings    ${name}    Leanne Graham
    Log    JSONPath $.name → ${name}    console=True

    ${email_list}=    Get Value From Json    ${json}    $.email
    ${email}=    Set Variable    ${email_list}[0]
    Should Contain    ${email}    @
    Log    JSONPath $.email → ${email}    console=True

    # Deep nested extraction
    ${city_list}=    Get Value From Json    ${json}    $.address.city
    ${city}=    Set Variable    ${city_list}[0]
    Should Be Equal As Strings    ${city}    Gwenborough
    Log    JSONPath $.address.city → ${city}    console=True

    ${company_list}=    Get Value From Json    ${json}    $.company.name
    ${company}=    Set Variable    ${company_list}[0]
    Log    JSONPath $.company.name → ${company}    console=True

JSONPath On List Response
    [Documentation]    Demonstrates JSONPath queries on array responses
    [Tags]    advanced    jsonpath
    ${response}=    GET On Session    api    /posts
    ${posts}=    Set Variable    ${response.json()}

    # Get the first post's title
    ${first_post}=    Set Variable    ${posts}[0]
    ${json_dict}=    Convert To Dictionary    ${first_post}
    ${title_list}=    Get Value From Json    ${json_dict}    $.title
    Should Not Be Empty    ${title_list}[0]
    Log    First post title: ${title_list}[0]    console=True

# ============================================================================
# MULTIPLE ENDPOINTS & AGGREGATION
# ============================================================================

Aggregate Data From Multiple Endpoints
    [Documentation]    Fetches data from users and posts, then cross-references
    [Tags]    advanced    aggregation
    # Get all users
    ${users_resp}=    Get All Users
    ${users}=    Set Variable    ${users_resp.json()}
    ${user_count}=    Get Length    ${users}

    # Get all posts
    ${posts_resp}=    Get All Posts
    ${posts}=    Set Variable    ${posts_resp.json()}
    ${post_count}=    Get Length    ${posts}

    Log    Total users: ${user_count}    console=True
    Log    Total posts: ${post_count}    console=True

    # Cross-reference: count posts per user
    ${user1_posts}=    Get Posts By User    1
    ${user1_post_count}=    Get Length    ${user1_posts.json()}
    Should Be Equal As Integers    ${user1_post_count}    10
    Log    User 1 has ${user1_post_count} posts    console=True

Verify Comments Reference Valid Posts
    [Documentation]    Verifies that comments reference valid postIds
    [Tags]    advanced    cross-reference
    # Get comments for post 1
    ${comments_resp}=    Get Comments For Post    1
    ${comments}=    Set Variable    ${comments_resp.json()}

    FOR    ${comment}    IN    @{comments}
        # Verify each comment has valid structure
        Validate Comment Object    ${comment}
        # Verify the postId references an existing post
        ${post_resp}=    Get Single Post    ${comment}[postId]
        Verify Response Status    ${post_resp}    200
    END
    Log    All comments reference valid posts    console=True

# ============================================================================
# ENVIRONMENT-BASED CONFIGURATION
# ============================================================================

Test With Environment Variables
    [Documentation]    Demonstrates using environment variables for configuration
    ...                Best practice: externalize URLs and secrets
    [Tags]    advanced    config    environment
    ${env_url}=    Get Environment Variable    API_BASE_URL    default=https://jsonplaceholder.typicode.com
    Log    Using API URL: ${env_url}    console=True
    Should Not Be Empty    ${env_url}

# ============================================================================
# CONDITIONAL TEST EXECUTION
# ============================================================================

Skip Test Based On Condition
    [Documentation]    Demonstrates conditional test skipping
    ...                Useful for environment-specific tests
    [Tags]    advanced    conditional
    ${env}=    Get Environment Variable    TEST_ENV    default=staging
    IF    '${env}' == 'production'
        Skip    Skipping destructive test in production environment
    END
    # This code runs only in non-production
    ${response}=    Create New Post    Conditional Post    Only in non-prod    1
    Verify Response Status    ${response}    201
    Log    Test ran because TEST_ENV=${env} (not production)    console=True

Conditional Logic With IF ELSE
    [Documentation]    Demonstrates IF/ELSE IF/ELSE control flow
    [Tags]    advanced    conditional    educational
    ${response}=    Get All Posts
    ${posts}=    Set Variable    ${response.json()}
    ${count}=    Get Length    ${posts}

    IF    ${count} > 50
        Log    Large dataset: ${count} posts    console=True
    ELSE IF    ${count} > 10
        Log    Medium dataset: ${count} posts    console=True
    ELSE
        Log    Small dataset: ${count} posts    console=True
    END

# ============================================================================
# PERFORMANCE COMPARISON
# ============================================================================

Compare Response Times Across Endpoints
    [Documentation]    Compares response times for different endpoints
    [Tags]    advanced    performance
    # Time the /posts endpoint
    ${posts_resp}=    GET On Session    api    /posts
    ${posts_time}=    Evaluate    ${posts_resp.elapsed.total_seconds()} * 1000

    # Time the /users endpoint
    ${users_resp}=    GET On Session    api    /users
    ${users_time}=    Evaluate    ${users_resp.elapsed.total_seconds()} * 1000

    # Time the /comments endpoint
    ${comments_resp}=    GET On Session    api    /comments
    ${comments_time}=    Evaluate    ${comments_resp.elapsed.total_seconds()} * 1000

    Log    /posts response time: ${posts_time}ms    console=True
    Log    /users response time: ${users_time}ms    console=True
    Log    /comments response time: ${comments_time}ms    console=True

    # All should be under 5 seconds
    Should Be True    ${posts_time} < 5000
    Should Be True    ${users_time} < 5000
    Should Be True    ${comments_time} < 5000
