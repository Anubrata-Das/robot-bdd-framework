*** Settings ***
Documentation     Suite 03: PUT, PATCH, and DELETE Request Tests
...               Covers: Full update (PUT), partial update (PATCH),
...               resource deletion (DELETE), and comparison of PUT vs PATCH.
...
...               API Under Test: https://jsonplaceholder.typicode.com
...               Note: JSONPlaceholder returns 200 for DELETE (not 204)

Resource          ../resources/common.resource
Resource          ../resources/api_keywords.resource

Suite Setup       Create API Session
Suite Teardown    Delete All Sessions

*** Test Cases ***
# ============================================================================
# PUT - FULL UPDATE
# ============================================================================

Update Post With PUT
    [Documentation]    Verify PUT /posts/{id} fully updates a post
    ...                PUT replaces the entire resource
    [Tags]    smoke    put    update
    ${response}=    Update Post Via PUT    1    Updated Title    Updated body content    1
    Verify Response Status    ${response}    200
    ${json}=    Set Variable    ${response.json()}
    Should Be Equal As Strings    ${json}[title]    Updated Title
    Should Be Equal As Strings    ${json}[body]    Updated body content
    Should Be Equal As Integers    ${json}[userId]    1
    Should Be Equal As Integers    ${json}[id]    1

Put Request Preserves Resource ID
    [Documentation]    Verify PUT response keeps the original resource ID
    [Tags]    put    validation
    ${response}=    Update Post Via PUT    5    New Title For Post 5    New body for post 5    1
    ${json}=    Set Variable    ${response.json()}
    Should Be Equal As Integers    ${json}[id]    5
    Log    PUT preserved ID: ${json}[id]    console=True

# ============================================================================
# PATCH - PARTIAL UPDATE
# ============================================================================

Update Post Title With PATCH
    [Documentation]    Verify PATCH /posts/{id} partially updates a post
    ...                PATCH only modifies specified fields
    [Tags]    smoke    patch    update
    ${response}=    Update Post Via PATCH    1    title=Patched Title Only
    Verify Response Status    ${response}    200
    ${json}=    Set Variable    ${response.json()}
    Should Be Equal As Strings    ${json}[title]    Patched Title Only
    # Other fields should be preserved (body, userId)
    Should Not Be Empty    ${json}[body]
    Log    PATCH updated title, body preserved: ${json}[body]    console=True

Update Post Body With PATCH
    [Documentation]    Verify PATCH can update only the body field
    [Tags]    patch    update
    ${response}=    Update Post Via PATCH    1    body=Only the body was changed
    Verify Response Status    ${response}    200
    ${json}=    Set Variable    ${response.json()}
    Should Be Equal As Strings    ${json}[body]    Only the body was changed

Patch Multiple Fields At Once
    [Documentation]    Verify PATCH can update multiple fields simultaneously
    [Tags]    patch    update
    ${response}=    Update Post Via PATCH    1    title=Multi Patched    body=Both fields changed
    Verify Response Status    ${response}    200
    ${json}=    Set Variable    ${response.json()}
    Should Be Equal As Strings    ${json}[title]    Multi Patched
    Should Be Equal As Strings    ${json}[body]    Both fields changed

# ============================================================================
# DELETE
# ============================================================================

Delete Post Successfully
    [Documentation]    Verify DELETE /posts/{id} returns 200
    ...                JSONPlaceholder returns 200 (not 204) for DELETE
    [Tags]    smoke    delete
    ${response}=    Delete Post    1
    Verify Response Status    ${response}    200
    Log    Post 1 deleted successfully    console=True

Delete Another Post
    [Documentation]    Verify deleting a different post also succeeds
    [Tags]    delete
    ${response}=    Delete Post    50
    Verify Response Status    ${response}    200

# ============================================================================
# PUT vs PATCH COMPARISON (Key Interview Topic!)
# ============================================================================

Compare PUT And PATCH Behavior
    [Documentation]    Demonstrates the difference between PUT and PATCH:
    ...                PUT  → Replaces the ENTIRE resource (all fields required)
    ...                PATCH → Updates ONLY the specified fields (partial update)
    [Tags]    put    patch    comparison    educational
    # ---- PUT: Full replacement (all fields must be provided) ----
    ${put_response}=    Update Post Via PUT    1    Full Replace Title    Full replace body    1
    ${put_json}=    Set Variable    ${put_response.json()}
    Should Be Equal As Strings    ${put_json}[title]    Full Replace Title
    Should Be Equal As Strings    ${put_json}[body]    Full replace body
    Should Be Equal As Integers    ${put_json}[userId]    1
    Log    PUT: All fields were replaced    console=True

    # ---- PATCH: Partial update (only specified fields change) ----
    ${patch_response}=    Update Post Via PATCH    1    title=Only Title Changed
    ${patch_json}=    Set Variable    ${patch_response.json()}
    Should Be Equal As Strings    ${patch_json}[title]    Only Title Changed
    # Body is preserved because PATCH only modifies what you send
    Should Not Be Empty    ${patch_json}[body]
    Log    PATCH: Only title changed, body preserved    console=True
    Log    ----    console=True
    Log    KEY DIFFERENCE:    console=True
    Log    PUT = Full replacement (missing fields get removed)    console=True
    Log    PATCH = Partial update (unspecified fields stay intact)    console=True
