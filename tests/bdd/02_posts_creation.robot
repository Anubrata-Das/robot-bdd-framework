*** Settings ***
Documentation     Feature: Posts Creation
...               As an API consumer
...               I want to create new posts via the JSONPlaceholder API
...               So that I can publish content to the platform
...
...               Covers: POST /posts, request body handling, response validation

Resource          ../../resources/bdd_keywords.resource

Suite Setup       Given the API is available
Suite Teardown    Delete All Sessions

*** Test Cases ***
# ============================================================================
# Scenario: Create a new post successfully
# ============================================================================

Create A New Post With Valid Data
    [Documentation]    Scenario: Successfully create a new post
    ...                Given the API is available
    ...                When I create a new post with valid data
    ...                Then the post is created and returned with an ID
    [Tags]    bdd    smoke    post    create
    When I create a new post with title "My BDD Test Post" and body "Created using BDD approach" for user 1
    Then the response status code should be 201
    And the response field "title" should be "My BDD Test Post"
    And the response field "body" should be "Created using BDD approach"
    And the response field "userId" should be integer 1
    And the created post ID should be a positive integer

# ============================================================================
# Scenario: Create a post with different user
# ============================================================================

Create A Post As A Different User
    [Documentation]    Scenario: Create a post assigned to a different user
    ...                When I create a new post as user 5
    ...                Then the post should be linked to user 5
    [Tags]    bdd    post    create
    When I create a new post with title "User 5 Post" and body "Posted by user five" for user 5
    Then the response status code should be 201
    And the response field "userId" should be integer 5

# ============================================================================
# Scenario: Create post with prepared payload
# ============================================================================

Create A Post Using A Prepared Payload
    [Documentation]    Scenario: Create a post from a pre-defined payload
    ...                Given I have a valid post payload
    ...                When I submit the payload
    ...                Then the post is created successfully
    [Tags]    bdd    post    create
    Given a valid post payload with title "Prepared Post" and body "Using prepared data" for user 3
    When I create a new post with the prepared payload
    Then the response status code should be 201
    And the response field "title" should be "Prepared Post"
    And the response field "body" should be "Using prepared data"

# ============================================================================
# Scenario: Create a post with special characters
# ============================================================================

Create A Post With Special Characters
    [Documentation]    Scenario: Successfully create a post with unicode and special characters
    ...                When I create a post with special characters in the title
    ...                Then the post should be created with the characters preserved
    [Tags]    bdd    post    create    edge-case
    When I create a new post with title "Héllo Wörld @#$" and body "Spëcial chars: ñ, ü" for user 1
    Then the response status code should be 201
    And the response field "title" should be "Héllo Wörld @#$"

# ============================================================================
# Scenario: Verify generated ID on creation
# ============================================================================

Verify Created Post Receives An Auto-Generated ID
    [Documentation]    Scenario: New posts should receive an auto-generated positive ID
    ...                When I create a post
    ...                Then the response should include a generated ID
    [Tags]    bdd    post    validation
    When I create a new post with title "ID Check Post" and body "Verify ID generation" for user 1
    Then the response status code should be 201
    And the response should contain the key "id"
    And the created post ID should be a positive integer
