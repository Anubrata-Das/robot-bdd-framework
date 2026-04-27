*** Settings ***
Documentation     Feature: Posts Retrieval
...               As an API consumer
...               I want to retrieve posts from the JSONPlaceholder API
...               So that I can display post content in my application
...
...               Covers: GET /posts, GET /posts/{id}, query parameters, filtering

Resource          ../../resources/bdd_keywords.resource

Suite Setup       Given the API is available
Suite Teardown    Delete All Sessions

*** Test Cases ***
# ============================================================================
# Scenario: Retrieve all posts
# ============================================================================

Retrieve All Posts From The API
    [Documentation]    Scenario: Successfully retrieve the complete list of posts
    ...                Given there are posts in the system
    ...                When I request all posts
    ...                Then the response should contain 100 items
    [Tags]    bdd    smoke    get    posts
    Given there are posts in the system
    When I request all posts
    Then the response status code should be 200
    And the response should contain 100 items
    And each post should have a valid structure

# ============================================================================
# Scenario: Retrieve a single post by ID
# ============================================================================

Retrieve A Single Post By Its ID
    [Documentation]    Scenario: Successfully retrieve a specific post by ID
    ...                Given a post exists with ID 1
    ...                When I request post with ID 1
    ...                Then the post data should be returned
    [Tags]    bdd    smoke    get    posts
    Given a post exists with ID 1
    When I request post with ID 1
    Then the response status code should be 200
    And the post should have a valid structure
    And the response field "id" should be integer 1
    And the response field "userId" should be integer 1

# ============================================================================
# Scenario: Request a non-existent post
# ============================================================================

Request A Post That Does Not Exist
    [Documentation]    Scenario: Receive 404 when requesting a non-existent post
    ...                When I request a non-existent post
    ...                Then the API returns a 404 status
    [Tags]    bdd    negative    get    posts
    When I request a non-existent post with ID 9999
    Then the response status code should be 404

# ============================================================================
# Scenario: Filter posts by user ID
# ============================================================================

Filter Posts By A Specific User
    [Documentation]    Scenario: Retrieve only posts belonging to a specific user
    ...                Given there are posts in the system
    ...                When I filter posts by user ID
    ...                Then only that user's posts are returned
    [Tags]    bdd    get    filter    posts
    Given there are posts in the system
    When I request posts filtered by user ID 1
    Then the response status code should be 200
    And the response should contain 10 items
    And all posts should belong to user 1

# ============================================================================
# Scenario: Verify response headers
# ============================================================================

Verify Response Content Type Is JSON
    [Documentation]    Scenario: API responses should have proper Content-Type header
    ...                When I request all posts
    ...                Then the Content-Type header should indicate JSON
    [Tags]    bdd    get    headers
    When I request all posts
    Then the response status code should be 200
    And the Content-Type header should be "application/json"

# ============================================================================
# Scenario: Verify response time
# ============================================================================

API Should Respond Within Acceptable Time
    [Documentation]    Scenario: API should respond within 5 seconds
    ...                When I request a single post
    ...                Then the response should be fast
    [Tags]    bdd    get    performance
    When I request post with ID 1
    Then the response status code should be 200
    And the response time should be under 5000 milliseconds
