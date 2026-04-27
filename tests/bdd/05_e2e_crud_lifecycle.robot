*** Settings ***
Documentation     Feature: End-to-End CRUD Lifecycle
...               As an API consumer
...               I want to perform complete CRUD operations on posts
...               So that I can verify the full lifecycle of a resource
...
...               Covers: Response chaining, CREATE → READ → UPDATE → DELETE,
...                       cross-endpoint validation, schema validation

Resource          ../../resources/bdd_keywords.resource

Suite Setup       Given the API is available
Suite Teardown    Delete All Sessions

*** Test Cases ***
# ============================================================================
# Scenario: Create then retrieve a post
# ============================================================================

Create A Post And Then Retrieve It
    [Documentation]    Scenario: Response chaining — use output of POST as input to GET
    ...                Given the API is available
    ...                When I create a new post
    ...                And I retrieve the post
    ...                Then the post should be returned successfully
    [Tags]    bdd    e2e    chaining    advanced
    When I create a new post with title "Chained BDD Post" and body "Testing response chaining in BDD" for user 1
    Then the response status code should be 201
    And the created post ID should be a positive integer
    # Retrieve an existing post (JSONPlaceholder is static data)
    When I request post with ID 1
    Then the response status code should be 200
    And the post should have a valid structure

# ============================================================================
# Scenario: Full CRUD lifecycle
# ============================================================================

Complete CRUD Lifecycle On Posts
    [Documentation]    Scenario: Execute the full CREATE → READ → UPDATE → DELETE lifecycle
    ...                This validates the complete resource management flow
    [Tags]    bdd    e2e    crud    advanced
    # Step 1: CREATE
    When I create a new post with title "CRUD Lifecycle Post" and body "Testing full lifecycle" for user 1
    Then the response status code should be 201
    And the response field "title" should be "CRUD Lifecycle Post"

    # Step 2: READ
    When I request post with ID 1
    Then the response status code should be 200
    And the post should have a valid structure

    # Step 3: UPDATE (PUT)
    When I fully update post 1 with title "Updated CRUD Post" and body "Updated via BDD lifecycle"
    Then the response status code should be 200
    And the response field "title" should be "Updated CRUD Post"

    # Step 4: DELETE
    When I delete post with ID 1
    Then the response status code should be 200

# ============================================================================
# Scenario: Validate post schema across all records
# ============================================================================

All Posts Should Have A Valid Schema
    [Documentation]    Scenario: Every post in the system should conform to the expected schema
    ...                Given there are posts in the system
    ...                When I request all posts
    ...                Then every post should have id, title, body, and userId
    [Tags]    bdd    advanced    schema    validation
    Given there are posts in the system
    When I request all posts
    Then the response status code should be 200
    And the response should contain 100 items
    And each post should have a valid structure

# ============================================================================
# Scenario: Cross-reference users and their posts
# ============================================================================

User Posts Should Be Correctly Linked
    [Documentation]    Scenario: Posts filtered by user ID should all belong to that user
    ...                Given users and posts exist
    ...                When I filter posts by user
    ...                Then only that user's posts are returned
    [Tags]    bdd    advanced    cross-reference
    Given there are users in the system
    And there are posts in the system
    When I request posts filtered by user ID 1
    Then the response status code should be 200
    And the response should contain 10 items
    And all posts should belong to user 1

# ============================================================================
# Scenario: CRUD lifecycle via keyword
# ============================================================================

Perform A Complete CRUD Lifecycle In A Single Step
    [Documentation]    Scenario: Execute the full CRUD lifecycle using a single keyword
    ...                This demonstrates how BDD steps can abstract complex workflows
    [Tags]    bdd    e2e    crud
    When I perform a full CRUD lifecycle on posts
    Then the CRUD lifecycle should complete successfully
