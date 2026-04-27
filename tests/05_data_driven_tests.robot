*** Settings ***
Documentation     Suite 05: Data-Driven API Tests
...               Covers: Template-based tests, loop-based data-driven testing,
...               FOR IN ZIP, FOR IN RANGE, and parameterized test execution.
...
...               API Under Test: https://jsonplaceholder.typicode.com

Resource          ../resources/common.resource
Resource          ../resources/api_keywords.resource

Suite Setup       Create API Session
Suite Teardown    Delete All Sessions

*** Test Cases ***
# ============================================================================
# DATA-DRIVEN WITH TEST TEMPLATE (POST)
# ============================================================================

Create Post - Tech Article
    [Documentation]    Data-driven: Create a tech article post
    [Tags]    data-driven    post
    [Template]    Create And Verify Post
    Understanding REST APIs    A deep dive into REST API concepts    1    201

Create Post - Tutorial
    [Documentation]    Data-driven: Create a tutorial post
    [Tags]    data-driven    post
    [Template]    Create And Verify Post
    Robot Framework Tutorial    Learn RF from scratch    2    201

Create Post - Review
    [Documentation]    Data-driven: Create a review post
    [Tags]    data-driven    post
    [Template]    Create And Verify Post
    API Testing Tools Review    Comparing popular testing tools    3    201

Create Post - News
    [Documentation]    Data-driven: Create a news post
    [Tags]    data-driven    post
    [Template]    Create And Verify Post
    Latest Testing Trends    What is new in test automation    4    201

# ============================================================================
# DATA-DRIVEN GET TESTS
# ============================================================================

Get User - Leanne Graham
    [Documentation]    Verify user 1 is Leanne Graham
    [Tags]    data-driven    get
    [Template]    Get And Verify User Exists
    1    Leanne Graham

Get User - Ervin Howell
    [Documentation]    Verify user 2 is Ervin Howell
    [Tags]    data-driven    get
    [Template]    Get And Verify User Exists
    2    Ervin Howell

Get User - Clementine Bauch
    [Documentation]    Verify user 3 is Clementine Bauch
    [Tags]    data-driven    get
    [Template]    Get And Verify User Exists
    3    Clementine Bauch

Get User - Patricia Lebsack
    [Documentation]    Verify user 4 is Patricia Lebsack
    [Tags]    data-driven    get
    [Template]    Get And Verify User Exists
    4    Patricia Lebsack

# ============================================================================
# DATA-DRIVEN: VERIFY POST BELONGS TO USER
# ============================================================================

Post 1 Belongs To User 1
    [Documentation]    Verify post 1 belongs to user 1
    [Tags]    data-driven    validation
    [Template]    Verify Post Belongs To User
    1    1

Post 11 Belongs To User 2
    [Documentation]    Verify post 11 belongs to user 2
    [Tags]    data-driven    validation
    [Template]    Verify Post Belongs To User
    11    2

Post 21 Belongs To User 3
    [Documentation]    Verify post 21 belongs to user 3
    [Tags]    data-driven    validation
    [Template]    Verify Post Belongs To User
    21    3

# ============================================================================
# LOOP-BASED DATA-DRIVEN TESTS
# ============================================================================

Create Multiple Posts In A Loop
    [Documentation]    Demonstrates creating multiple posts using a FOR loop
    ...                Alternative to template-based data-driven testing
    [Tags]    data-driven    loop    advanced
    @{titles}=    Create List    Alpha Post    Beta Post    Gamma Post    Delta Post
    @{bodies}=    Create List    Alpha body    Beta body    Gamma body    Delta body

    FOR    ${title}    ${body}    IN ZIP    ${titles}    ${bodies}
        ${response}=    Create New Post    ${title}    ${body}    1
        Verify Response Status    ${response}    201
        ${json}=    Set Variable    ${response.json()}
        Should Be Equal As Strings    ${json}[title]    ${title}
        Should Be Equal As Strings    ${json}[body]    ${body}
        Log    Created: ${title} (ID: ${json}[id])    console=True
    END

Verify Multiple Users Exist Using FOR IN RANGE
    [Documentation]    Uses FOR IN RANGE to verify users 1 through 5 exist
    [Tags]    data-driven    loop    for-range
    FOR    ${user_id}    IN RANGE    1    6
        ${response}=    Get Single User    ${user_id}
        Verify Response Status    ${response}    200
        ${json}=    Set Variable    ${response.json()}
        Should Be Equal As Integers    ${json}[id]    ${user_id}
        Log    User ${user_id}: ${json}[name]    console=True
    END

Verify All Todos For User 1
    [Documentation]    Uses a loop to fetch and validate all todos for a user
    [Tags]    data-driven    loop    todos
    ${params}=    Create Dictionary    userId=${1}
    ${response}=    GET On Session    api    /todos    params=${params}
    Verify Response Status    ${response}    200
    ${todos}=    Set Variable    ${response.json()}
    ${count}=    Get Length    ${todos}
    Should Be True    ${count} > 0
    Log    User 1 has ${count} todos    console=True
    FOR    ${todo}    IN    @{todos}
        Should Be Equal As Integers    ${todo}[userId]    1
        Dictionary Should Contain Key    ${todo}    title
        Dictionary Should Contain Key    ${todo}    completed
    END

*** Keywords ***
Create And Verify Post
    [Documentation]    Template keyword: Creates a post and verifies the response
    [Arguments]    ${title}    ${body_text}    ${user_id}    ${expected_status}
    ${body}=    Create Dictionary    title=${title}    body=${body_text}    userId=${user_id}
    ${response}=    POST On Session    api    /posts    json=${body}    expected_status=${expected_status}
    Verify Response Status    ${response}    ${expected_status}
    ${json}=    Set Variable    ${response.json()}
    Should Be Equal As Strings    ${json}[title]    ${title}
    Should Be Equal As Strings    ${json}[body]    ${body_text}

Get And Verify User Exists
    [Documentation]    Template keyword: Gets a user by ID and verifies the name
    [Arguments]    ${user_id}    ${expected_name}
    ${response}=    Get Single User    ${user_id}
    Verify Response Status    ${response}    200
    ${json}=    Set Variable    ${response.json()}
    Should Be Equal As Strings    ${json}[name]    ${expected_name}

Verify Post Belongs To User
    [Documentation]    Template keyword: Verifies a post's userId matches expected
    [Arguments]    ${post_id}    ${expected_user_id}
    ${response}=    Get Single Post    ${post_id}
    Verify Response Status    ${response}    200
    ${json}=    Set Variable    ${response.json()}
    Should Be Equal As Integers    ${json}[userId]    ${expected_user_id}
