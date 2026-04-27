*** Settings ***
Documentation     Feature: Posts Update & Deletion
...               As an API consumer
...               I want to update and delete posts via the JSONPlaceholder API
...               So that I can manage content on the platform
...
...               Covers: PUT /posts/{id}, PATCH /posts/{id}, DELETE /posts/{id}

Resource          ../../resources/bdd_keywords.resource

Suite Setup       Given the API is available
Suite Teardown    Delete All Sessions

*** Test Cases ***
# ============================================================================
# Scenario: Full update with PUT
# ============================================================================

Fully Update A Post Using PUT
    [Documentation]    Scenario: Replace an entire post resource using PUT
    ...                Given a post exists
    ...                When I fully update the post
    ...                Then all fields should reflect the new values
    [Tags]    bdd    smoke    put    update
    Given a post exists with ID 1
    When I fully update post 1 with title "Fully Updated Title" and body "Completely new body"
    Then the response status code should be 200
    And the response field "title" should be "Fully Updated Title"
    And the response field "body" should be "Completely new body"
    And the response field "id" should be integer 1

# ============================================================================
# Scenario: PUT preserves resource ID
# ============================================================================

PUT Request Should Preserve The Resource ID
    [Documentation]    Scenario: PUT should not change the resource ID
    ...                Given a post exists with ID 5
    ...                When I fully update the post
    ...                Then the ID should remain 5
    [Tags]    bdd    put    validation
    Given a post exists with ID 5
    When I fully update post 5 with title "New Title for Post 5" and body "New body for post 5"
    Then the response status code should be 200
    And the response field "id" should be integer 5

# ============================================================================
# Scenario: Partial update title with PATCH
# ============================================================================

Update Only The Post Title Using PATCH
    [Documentation]    Scenario: Update only the title field, leaving body unchanged
    ...                Given a post exists
    ...                When I PATCH only the title
    ...                Then the title changes but body is preserved
    [Tags]    bdd    smoke    patch    update
    Given a post exists with ID 1
    When I partially update post 1 with title "Patched Title Only"
    Then the response status code should be 200
    And the response field "title" should be "Patched Title Only"
    And the original body should be preserved

# ============================================================================
# Scenario: Partial update body with PATCH
# ============================================================================

Update Only The Post Body Using PATCH
    [Documentation]    Scenario: Update only the body field using PATCH
    ...                Given a post exists
    ...                When I PATCH only the body
    ...                Then only the body changes
    [Tags]    bdd    patch    update
    Given a post exists with ID 1
    When I partially update post 1 with body "Only this body was changed via PATCH"
    Then the response status code should be 200
    And the response field "body" should be "Only this body was changed via PATCH"

# ============================================================================
# Scenario: Delete a post
# ============================================================================

Delete An Existing Post
    [Documentation]    Scenario: Successfully delete a post by ID
    ...                Given a post exists
    ...                When I delete the post
    ...                Then the deletion is confirmed
    [Tags]    bdd    smoke    delete
    Given a post exists with ID 1
    When I delete post with ID 1
    Then the response status code should be 200

Delete Another Post
    [Documentation]    Scenario: Successfully delete a different post
    ...                Given a post exists with ID 50
    ...                When I delete the post
    ...                Then the deletion is confirmed
    [Tags]    bdd    delete
    Given a post exists with ID 50
    When I delete post with ID 50
    Then the response status code should be 200

# ============================================================================
# Scenario: PUT vs PATCH comparison
# ============================================================================

Demonstrate PUT Versus PATCH Behavior
    [Documentation]    Scenario: Illustrate the key difference between PUT and PATCH
    ...                PUT replaces the ENTIRE resource (all fields required)
    ...                PATCH updates ONLY the specified fields (partial update)
    [Tags]    bdd    put    patch    comparison    educational
    # PUT: Full replacement
    Given a post exists with ID 1
    When I fully update post 1 with title "PUT Full Replace" and body "PUT replaces everything"
    Then the response status code should be 200
    And the response field "title" should be "PUT Full Replace"
    And the response field "body" should be "PUT replaces everything"

    # PATCH: Partial update — only title changes, body stays
    When I partially update post 1 with title "PATCH Partial Only"
    Then the response status code should be 200
    And the response field "title" should be "PATCH Partial Only"
    And the original body should be preserved
