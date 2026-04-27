*** Settings ***
Documentation     Advanced API testing keywords for reuse across test suites.
...               Contains CRUD operations, validation, and assertion helpers
...               for the JSONPlaceholder API.

Library           RequestsLibrary
Library           Collections
Library           JSONLibrary
Library           String
Resource          common.resource

*** Keywords ***
# ============================================================================
# POST CRUD KEYWORDS
# ============================================================================

Get Single Post
    [Documentation]    Fetches a single post by ID and returns the response
    [Arguments]    ${post_id}
    ${response}=    GET On Session    api    /posts/${post_id}    expected_status=any
    RETURN    ${response}

Get All Posts
    [Documentation]    Fetches all posts (100 posts from JSONPlaceholder)
    ${response}=    GET On Session    api    /posts
    RETURN    ${response}

Get Posts By User
    [Documentation]    Fetches posts filtered by userId
    [Arguments]    ${user_id}
    ${params}=    Create Dictionary    userId=${user_id}
    ${response}=    GET On Session    api    /posts    params=${params}
    RETURN    ${response}

Create New Post
    [Documentation]    Creates a new post with the given title, body, and userId
    [Arguments]    ${title}    ${body_text}    ${user_id}=1
    ${body}=    Create Dictionary    title=${title}    body=${body_text}    userId=${user_id}
    ${response}=    POST On Session    api    /posts    json=${body}    expected_status=201
    RETURN    ${response}

Update Post Via PUT
    [Documentation]    Updates a post completely using PUT
    [Arguments]    ${post_id}    ${title}    ${body_text}    ${user_id}=1
    ${body}=    Create Dictionary    id=${post_id}    title=${title}    body=${body_text}    userId=${user_id}
    ${response}=    PUT On Session    api    /posts/${post_id}    json=${body}
    RETURN    ${response}

Update Post Via PATCH
    [Documentation]    Partially updates a post using PATCH
    [Arguments]    ${post_id}    &{fields}
    ${response}=    PATCH On Session    api    /posts/${post_id}    json=${fields}
    RETURN    ${response}

Delete Post
    [Documentation]    Deletes a post by ID
    [Arguments]    ${post_id}
    ${response}=    DELETE On Session    api    /posts/${post_id}    expected_status=200
    RETURN    ${response}

# ============================================================================
# USER KEYWORDS
# ============================================================================

Get Single User
    [Documentation]    Fetches a single user by ID
    [Arguments]    ${user_id}
    ${response}=    GET On Session    api    /users/${user_id}    expected_status=any
    RETURN    ${response}

Get All Users
    [Documentation]    Fetches all users (10 users from JSONPlaceholder)
    ${response}=    GET On Session    api    /users
    RETURN    ${response}

# ============================================================================
# COMMENT KEYWORDS
# ============================================================================

Get Comments For Post
    [Documentation]    Fetches all comments for a specific post
    [Arguments]    ${post_id}
    ${params}=    Create Dictionary    postId=${post_id}
    ${response}=    GET On Session    api    /comments    params=${params}
    RETURN    ${response}

# ============================================================================
# VALIDATION KEYWORDS
# ============================================================================

Validate Post Object
    [Documentation]    Validates that a post object contains required fields
    [Arguments]    ${post}
    Dictionary Should Contain Key    ${post}    id
    Dictionary Should Contain Key    ${post}    title
    Dictionary Should Contain Key    ${post}    body
    Dictionary Should Contain Key    ${post}    userId

Validate User Object
    [Documentation]    Validates that a user object contains required fields
    [Arguments]    ${user}
    Dictionary Should Contain Key    ${user}    id
    Dictionary Should Contain Key    ${user}    name
    Dictionary Should Contain Key    ${user}    username
    Dictionary Should Contain Key    ${user}    email
    Dictionary Should Contain Key    ${user}    address
    Dictionary Should Contain Key    ${user}    phone
    Dictionary Should Contain Key    ${user}    website
    Dictionary Should Contain Key    ${user}    company

Validate Comment Object
    [Documentation]    Validates that a comment object contains required fields
    [Arguments]    ${comment}
    Dictionary Should Contain Key    ${comment}    id
    Dictionary Should Contain Key    ${comment}    postId
    Dictionary Should Contain Key    ${comment}    name
    Dictionary Should Contain Key    ${comment}    email
    Dictionary Should Contain Key    ${comment}    body

Validate List Has Items
    [Documentation]    Validates that a list response is not empty
    [Arguments]    ${response}
    ${data}=    Set Variable    ${response.json()}
    ${length}=    Get Length    ${data}
    Should Be True    ${length} > 0    msg=Expected items in the response but got none

Verify JSON Value By JSONPath
    [Documentation]    Uses JSONLibrary to validate a value at a given JSONPath
    [Arguments]    ${json}    ${jsonpath}    ${expected_value}
    ${result}=    Get Value From Json    ${json}    ${jsonpath}
    Should Be Equal As Strings    ${result[0]}    ${expected_value}
