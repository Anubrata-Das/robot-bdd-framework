*** Settings ***
Documentation     BDD Step Definition Keywords
...               Maps Given/When/Then steps to API testing actions.
...               Robot Framework natively supports BDD with Given/When/Then prefixes.
...               These keywords are written WITHOUT the Given/When/Then prefix
...               since RF strips those prefixes before matching.

Library           RequestsLibrary
Library           Collections
Library           JSONLibrary
Library           String
Resource          common.resource
Resource          api_keywords.resource

*** Variables ***
# Shared state variables for step chaining
${RESPONSE}                 ${EMPTY}
${RESPONSE_JSON}            ${EMPTY}
${CREATED_RESOURCE_ID}      ${EMPTY}
${SAVED_POST_TITLE}         ${EMPTY}
${SAVED_POST_BODY}          ${EMPTY}

*** Keywords ***
# ============================================================================
# GIVEN STEPS — Preconditions & Setup
# ============================================================================

the API is available
    [Documentation]    Sets up a session to the JSONPlaceholder API
    Create API Session

a session is created with base URL "${url}"
    [Documentation]    Creates an API session with a custom base URL
    Create Session    api    ${url}    headers=${COMMON_HEADERS}    verify=${True}    timeout=${REQUEST_TIMEOUT}

a valid post payload with title "${title}" and body "${body}" for user ${user_id}
    [Documentation]    Prepares test data for a POST request
    Set Suite Variable    ${SAVED_POST_TITLE}    ${title}
    Set Suite Variable    ${SAVED_POST_BODY}    ${body}
    Set Suite Variable    ${SAVED_USER_ID}    ${user_id}

a post exists with ID ${post_id}
    [Documentation]    Verifies a post exists by fetching it
    ${response}=    Get Single Post    ${post_id}
    Verify Response Status    ${response}    200
    Set Suite Variable    ${RESPONSE}    ${response}

a user exists with ID ${user_id}
    [Documentation]    Verifies a user exists by fetching it
    ${response}=    Get Single User    ${user_id}
    Verify Response Status    ${response}    200
    Set Suite Variable    ${RESPONSE}    ${response}

there are posts in the system
    [Documentation]    Verifies at least one post exists
    ${response}=    Get All Posts
    Verify Response Status    ${response}    200
    ${posts}=    Set Variable    ${response.json()}
    ${count}=    Get Length    ${posts}
    Should Be True    ${count} > 0    msg=No posts found in the system
    Set Suite Variable    ${RESPONSE}    ${response}

there are users in the system
    [Documentation]    Verifies at least one user exists
    ${response}=    Get All Users
    Verify Response Status    ${response}    200
    ${users}=    Set Variable    ${response.json()}
    ${count}=    Get Length    ${users}
    Should Be True    ${count} > 0    msg=No users found in the system
    Set Suite Variable    ${RESPONSE}    ${response}

a post has been created with title "${title}" and body "${body}"
    [Documentation]    Creates a new post and stores the response
    ${response}=    Create New Post    ${title}    ${body}    1
    Set Suite Variable    ${RESPONSE}    ${response}
    Set Suite Variable    ${RESPONSE_JSON}    ${response.json()}
    Set Suite Variable    ${CREATED_RESOURCE_ID}    ${response.json()}[id]

# ============================================================================
# WHEN STEPS — Actions
# ============================================================================

I request all posts
    [Documentation]    Sends GET /posts
    ${response}=    Get All Posts
    Set Suite Variable    ${RESPONSE}    ${response}

I request post with ID ${post_id}
    [Documentation]    Sends GET /posts/{id}
    ${response}=    Get Single Post    ${post_id}
    Set Suite Variable    ${RESPONSE}    ${response}

I request a non-existent post with ID ${post_id}
    [Documentation]    Sends GET /posts/{id} expecting 404
    ${response}=    Get Single Post    ${post_id}
    Set Suite Variable    ${RESPONSE}    ${response}

I request all users
    [Documentation]    Sends GET /users
    ${response}=    Get All Users
    Set Suite Variable    ${RESPONSE}    ${response}

I request user with ID ${user_id}
    [Documentation]    Sends GET /users/{id}
    ${response}=    Get Single User    ${user_id}
    Set Suite Variable    ${RESPONSE}    ${response}

I request posts filtered by user ID ${user_id}
    [Documentation]    Sends GET /posts?userId={id}
    ${response}=    Get Posts By User    ${user_id}
    Set Suite Variable    ${RESPONSE}    ${response}

I request comments for post ID ${post_id}
    [Documentation]    Sends GET /comments?postId={id}
    ${response}=    Get Comments For Post    ${post_id}
    Set Suite Variable    ${RESPONSE}    ${response}

I create a new post with title "${title}" and body "${body}" for user ${user_id}
    [Documentation]    Sends POST /posts with provided data
    ${response}=    Create New Post    ${title}    ${body}    ${user_id}
    Set Suite Variable    ${RESPONSE}    ${response}
    Set Suite Variable    ${RESPONSE_JSON}    ${response.json()}
    Set Suite Variable    ${CREATED_RESOURCE_ID}    ${response.json()}[id]

I create a new post with the prepared payload
    [Documentation]    Creates a post using previously saved payload data
    ${response}=    Create New Post    ${SAVED_POST_TITLE}    ${SAVED_POST_BODY}    ${SAVED_USER_ID}
    Set Suite Variable    ${RESPONSE}    ${response}
    Set Suite Variable    ${RESPONSE_JSON}    ${response.json()}
    Set Suite Variable    ${CREATED_RESOURCE_ID}    ${response.json()}[id]

I fully update post ${post_id} with title "${title}" and body "${body}"
    [Documentation]    Sends PUT /posts/{id} with full resource replacement
    ${response}=    Update Post Via PUT    ${post_id}    ${title}    ${body}    1
    Set Suite Variable    ${RESPONSE}    ${response}
    Set Suite Variable    ${RESPONSE_JSON}    ${response.json()}

I partially update post ${post_id} with title "${title}"
    [Documentation]    Sends PATCH /posts/{id} with partial update
    ${response}=    Update Post Via PATCH    ${post_id}    title=${title}
    Set Suite Variable    ${RESPONSE}    ${response}
    Set Suite Variable    ${RESPONSE_JSON}    ${response.json()}

I partially update post ${post_id} with body "${body}"
    [Documentation]    Sends PATCH /posts/{id} updating only body
    ${response}=    Update Post Via PATCH    ${post_id}    body=${body}
    Set Suite Variable    ${RESPONSE}    ${response}
    Set Suite Variable    ${RESPONSE_JSON}    ${response.json()}

I delete post with ID ${post_id}
    [Documentation]    Sends DELETE /posts/{id}
    ${response}=    Delete Post    ${post_id}
    Set Suite Variable    ${RESPONSE}    ${response}

I perform a full CRUD lifecycle on posts
    [Documentation]    Executes CREATE → READ → UPDATE → DELETE
    # CREATE
    ${create_resp}=    Create New Post    BDD CRUD Post    BDD lifecycle body    1
    Verify Response Status    ${create_resp}    201
    Log    CRUD Step 1: CREATED    console=True

    # READ
    ${read_resp}=    Get Single Post    1
    Verify Response Status    ${read_resp}    200
    Log    CRUD Step 2: READ    console=True

    # UPDATE
    ${update_resp}=    Update Post Via PUT    1    Updated BDD Post    Updated BDD body    1
    Verify Response Status    ${update_resp}    200
    Log    CRUD Step 3: UPDATED    console=True

    # DELETE
    ${delete_resp}=    Delete Post    1
    Verify Response Status    ${delete_resp}    200
    Log    CRUD Step 4: DELETED    console=True

    Set Suite Variable    ${RESPONSE}    ${delete_resp}

# ============================================================================
# THEN STEPS — Assertions & Verification
# ============================================================================

the response status code should be ${expected_status}
    [Documentation]    Validates the HTTP response status code
    Verify Response Status    ${RESPONSE}    ${expected_status}

the response should contain ${expected_count} items
    [Documentation]    Validates the number of items in a list response
    ${data}=    Set Variable    ${RESPONSE.json()}
    ${count}=    Get Length    ${data}
    Should Be Equal As Integers    ${count}    ${expected_count}

the response should contain the key "${key}"
    [Documentation]    Validates a key exists in the JSON response
    ${json}=    Set Variable    ${RESPONSE.json()}
    Dictionary Should Contain Key    ${json}    ${key}

the response field "${key}" should be "${expected_value}"
    [Documentation]    Validates a specific field value in the response
    ${json}=    Set Variable    ${RESPONSE.json()}
    Should Be Equal As Strings    ${json}[${key}]    ${expected_value}

the response field "${key}" should be integer ${expected_value}
    [Documentation]    Validates a specific integer field value
    ${json}=    Set Variable    ${RESPONSE.json()}
    Should Be Equal As Integers    ${json}[${key}]    ${expected_value}

the post should have a valid structure
    [Documentation]    Validates structure of a post response
    ${json}=    Set Variable    ${RESPONSE.json()}
    Validate Post Object    ${json}

the user should have a valid structure
    [Documentation]    Validates structure of a user response
    ${json}=    Set Variable    ${RESPONSE.json()}
    Validate User Object    ${json}

the response should contain "${text}"
    [Documentation]    Validates response body contains specific text
    Should Contain    ${RESPONSE.text}    ${text}

the response should have a non-empty body
    [Documentation]    Validates response body is not empty
    Should Not Be Empty    ${RESPONSE.text}

the response time should be under ${max_ms} milliseconds
    [Documentation]    Validates the response completes within time limit
    Verify Response Time Is Acceptable    ${RESPONSE}    ${max_ms}

the Content-Type header should be "application/json"
    [Documentation]    Validates the Content-Type response header
    Should Contain    ${RESPONSE.headers}[Content-Type]    application/json

all posts should belong to user ${expected_user_id}
    [Documentation]    Validates all posts in the response belong to a specific user
    ${posts}=    Set Variable    ${RESPONSE.json()}
    FOR    ${post}    IN    @{posts}
        Should Be Equal As Integers    ${post}[userId]    ${expected_user_id}
    END

all comments should reference post ${expected_post_id}
    [Documentation]    Validates all comments reference a specific post
    ${comments}=    Set Variable    ${RESPONSE.json()}
    FOR    ${comment}    IN    @{comments}
        Should Be Equal As Integers    ${comment}[postId]    ${expected_post_id}
        Validate Comment Object    ${comment}
    END

the created post ID should be a positive integer
    [Documentation]    Validates the auto-generated ID is positive
    Should Be True    ${CREATED_RESOURCE_ID} > 0

each post should have a valid structure
    [Documentation]    Validates every post in a list response
    ${posts}=    Set Variable    ${RESPONSE.json()}
    FOR    ${post}    IN    @{posts}
        Validate Post Object    ${post}
        Should Be True    ${post}[id] > 0
        Should Not Be Empty    ${post}[title]
        Should Not Be Empty    ${post}[body]
    END

the user should have nested address information
    [Documentation]    Validates nested address object in user response
    ${json}=    Set Variable    ${RESPONSE.json()}
    Dictionary Should Contain Key    ${json}[address]    street
    Dictionary Should Contain Key    ${json}[address]    suite
    Dictionary Should Contain Key    ${json}[address]    city
    Dictionary Should Contain Key    ${json}[address]    zipcode
    Dictionary Should Contain Key    ${json}[address][geo]    lat
    Dictionary Should Contain Key    ${json}[address][geo]    lng

the user should have nested company information
    [Documentation]    Validates nested company object in user response
    ${json}=    Set Variable    ${RESPONSE.json()}
    Dictionary Should Contain Key    ${json}[company]    name
    Dictionary Should Contain Key    ${json}[company]    catchPhrase
    Dictionary Should Contain Key    ${json}[company]    bs

the CRUD lifecycle should complete successfully
    [Documentation]    Verifies the last CRUD operation returned a success status
    Verify Response Status    ${RESPONSE}    200

the response body should not be empty
    [Documentation]    Validates that response body has content
    Should Not Be Empty    ${RESPONSE.text}

the original body should be preserved
    [Documentation]    Validates that unpatched fields are preserved after PATCH
    ${json}=    Set Variable    ${RESPONSE.json()}
    Should Not Be Empty    ${json}[body]
