*** Settings ***
Documentation     Suite 02: POST Request Tests
...               Covers: Creating resources, request body handling,
...               response validation, and edge case testing.
...
...               API Under Test: https://jsonplaceholder.typicode.com

Resource          ../resources/common.resource
Resource          ../resources/api_keywords.resource

Suite Setup       Create API Session
Suite Teardown    Delete All Sessions

*** Test Cases ***
# ============================================================================
# CREATE POST (POST)
# ============================================================================

Create Post Successfully
    [Documentation]    Verify that POST /posts creates a new post
    ...                and returns 201 with the created data
    [Tags]    smoke    post    create
    ${response}=    Create New Post    My First Post    This is the body of my first post    1
    Verify Response Status    ${response}    201
    ${json}=    Set Variable    ${response.json()}
    Should Be Equal As Strings    ${json}[title]    My First Post
    Should Be Equal As Strings    ${json}[body]    This is the body of my first post
    Should Be Equal As Integers    ${json}[userId]    1
    Dictionary Should Contain Key    ${json}    id
    Log    Created post with ID: ${json}[id]    console=True

Create Post With Different Data
    [Documentation]    Verify creating a post with different valid data
    [Tags]    post    create
    ${response}=    Create New Post    Robot Framework Guide    Learn API testing with RF    2
    Verify Response Status    ${response}    201
    ${json}=    Set Variable    ${response.json()}
    Should Be Equal As Strings    ${json}[title]    Robot Framework Guide
    Should Be Equal As Integers    ${json}[userId]    2

Create Post With Special Characters In Title
    [Documentation]    Verify creating a post with special characters
    [Tags]    post    create    edge-case
    ${response}=    Create New Post    Héllo Wörld! @#$%    Body with spëcial chars: ñ, ü, ß    1
    Verify Response Status    ${response}    201
    ${json}=    Set Variable    ${response.json()}
    Should Be Equal As Strings    ${json}[title]    Héllo Wörld! @#$%

Create Post With Long Body Text
    [Documentation]    Verify creating a post with a long body
    [Tags]    post    create    edge-case
    ${long_body}=    Evaluate    "Lorem ipsum dolor sit amet. " * 50
    ${response}=    Create New Post    Long Body Post    ${long_body}    1
    Verify Response Status    ${response}    201

# ============================================================================
# POST WITH RAW JSON BODY
# ============================================================================

Create Post With Additional Fields
    [Documentation]    Demonstrates sending extra fields in the body
    [Tags]    post    advanced
    ${body}=    Create Dictionary
    ...    title=Extended Post
    ...    body=Post with extra fields
    ...    userId=${1}
    ...    category=testing
    ...    priority=high
    ${response}=    POST On Session    api    /posts    json=${body}    expected_status=201
    ${json}=    Set Variable    ${response.json()}
    Should Be Equal As Strings    ${json}[title]    Extended Post

# ============================================================================
# POST RESPONSE VALIDATION
# ============================================================================

Verify Created Post Returns Auto-Generated ID
    [Documentation]    Verify the server returns an ID for the new post
    ...                JSONPlaceholder always returns id=101 for new posts
    [Tags]    post    validation
    ${response}=    Create New Post    ID Test Post    Check that ID is returned    1
    ${json}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json}    id
    Should Be True    ${json}[id] > 0    msg=ID should be a positive integer
    Log    Auto-generated ID: ${json}[id]    console=True

Verify POST Returns Exactly What Was Sent
    [Documentation]    Verify the response echoes back all sent fields
    [Tags]    post    validation
    ${title}=    Set Variable    Echo Test Post
    ${body_text}=    Set Variable    This should be echoed back
    ${response}=    Create New Post    ${title}    ${body_text}    3
    ${json}=    Set Variable    ${response.json()}
    Should Be Equal As Strings    ${json}[title]    ${title}
    Should Be Equal As Strings    ${json}[body]    ${body_text}
    Should Be Equal As Integers    ${json}[userId]    3

Create Two Posts And Verify Both Succeed
    [Documentation]    Verify multiple sequential POST requests all succeed
    [Tags]    post    validation
    ${resp1}=    Create New Post    Post One    Body of post one    1
    ${resp2}=    Create New Post    Post Two    Body of post two    2
    Verify Response Status    ${resp1}    201
    Verify Response Status    ${resp2}    201
    Should Be Equal As Strings    ${resp1.json()}[title]    Post One
    Should Be Equal As Strings    ${resp2.json()}[title]    Post Two
