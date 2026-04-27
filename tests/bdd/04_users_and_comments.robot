*** Settings ***
Documentation     Feature: Users & Comments
...               As an API consumer
...               I want to retrieve users and comments from the JSONPlaceholder API
...               So that I can access user profiles and post discussions
...
...               Covers: GET /users, GET /users/{id}, GET /comments,
...                       nested JSON validation (address, company, geo)

Resource          ../../resources/bdd_keywords.resource

Suite Setup       Given the API is available
Suite Teardown    Delete All Sessions

*** Test Cases ***
# ============================================================================
# Scenario: Retrieve all users
# ============================================================================

Retrieve All Users From The API
    [Documentation]    Scenario: Successfully retrieve the complete list of users
    ...                Given there are users in the system
    ...                When I request all users
    ...                Then 10 users should be returned
    [Tags]    bdd    smoke    get    users
    Given there are users in the system
    When I request all users
    Then the response status code should be 200
    And the response should contain 10 items

# ============================================================================
# Scenario: Retrieve a single user by ID
# ============================================================================

Retrieve A Single User By Their ID
    [Documentation]    Scenario: Successfully retrieve a specific user by ID
    ...                Given a user exists with ID 1
    ...                When I request user with ID 1
    ...                Then the user data should be returned
    [Tags]    bdd    smoke    get    users
    Given a user exists with ID 1
    When I request user with ID 1
    Then the response status code should be 200
    And the user should have a valid structure
    And the response field "name" should be "Leanne Graham"
    And the response field "email" should be "Sincere@april.biz"

# ============================================================================
# Scenario: Verify user has nested address
# ============================================================================

User Should Have Nested Address With Geo Coordinates
    [Documentation]    Scenario: User response should contain nested address with geo
    ...                Given a user exists
    ...                When I request the user
    ...                Then the response includes nested address data
    [Tags]    bdd    get    users    nested-json
    When I request user with ID 1
    Then the response status code should be 200
    And the user should have nested address information

# ============================================================================
# Scenario: Verify user has nested company
# ============================================================================

User Should Have Nested Company Information
    [Documentation]    Scenario: User response should contain nested company object
    ...                Given a user exists
    ...                When I request the user
    ...                Then the response includes company data
    [Tags]    bdd    get    users    nested-json
    When I request user with ID 1
    Then the response status code should be 200
    And the user should have nested company information

# ============================================================================
# Scenario: Retrieve comments for a specific post
# ============================================================================

Retrieve Comments For A Specific Post
    [Documentation]    Scenario: Get all comments belonging to a specific post
    ...                Given a post exists
    ...                When I request comments for the post
    ...                Then the comments should reference the correct post
    [Tags]    bdd    get    comments    filter
    Given a post exists with ID 1
    When I request comments for post ID 1
    Then the response status code should be 200
    And the response should contain 5 items
    And all comments should reference post 1
