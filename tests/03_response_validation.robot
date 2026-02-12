*** Settings ***
Documentation       Tests demonstrating advanced response validation techniques,
...                 including JSON body inspection, header checks, and nested
...                 field extraction.
Library             Browser
Library             Collections
Library             ../resources/python/response_validator.py
Resource            ../resources/keywords/api_testing.resource

Suite Setup         Setup API Testing Context
...                     base_url=https://jsonplaceholder.typicode.com
...                     headless=${True}
Suite Teardown      Teardown API Testing Context


*** Test Cases ***
Validate JSON Response Structure
    [Documentation]    Validates that the response body contains all expected fields.
    ${response}=    Send GET Request    /posts/1
    Response Should Be OK    ${response}
    Response Body Should Match Structure    ${response}    ${{["userId", "id", "title", "body"]}}

Validate Response Headers Contain Content Type
    [Documentation]    Checks that the response includes a Content-Type header.
    ${response}=    Send GET Request    /posts/1
    Response Headers Should Contain    ${response}    content-type

Extract Nested Response Field
    [Documentation]    Extracts a specific field from the JSON response body.
    ${response}=    Send GET Request    /posts/1
    ${user_id}=    Extract Response Field    ${response}    userId
    Should Be Equal As Integers    ${user_id}    1

Validate Response Is Valid JSON
    [Documentation]    Asserts that the response body can be parsed as JSON.
    ${response}=    Send GET Request    /posts/1
    ${parsed_body}=    Response Should Be JSON    ${response}
    Dictionary Should Contain Key    ${parsed_body}    title

Validate List Response Length
    [Documentation]    Validates the length of a list response.
    ${response}=    Send GET Request    /posts
    Response Should Be OK    ${response}
    ${length}=    Get Length    ${response.body}
    Should Be True    ${length} == 100
    ...    msg=JSONPlaceholder /posts should return 100 posts

Validate POST Response Echoes Request Data
    [Documentation]    Verifies that a POST response echoes back the submitted data.
    ${body}=    Set Variable    {"title": "Validation Test", "body": "Test body text", "userId": 42}
    ${response}=    Send POST Request    /posts    ${body}
    Response Status Should Be    ${response}    201
    Response Body Value Should Be    ${response}    title    Validation Test
    Response Body Value Should Be    ${response}    userId    42

Validate Status Codes For Different Scenarios
    [Documentation]    Tests various HTTP status code scenarios.
    # Successful request
    ${response}=    Send GET Request    /posts/1
    Response Status Should Be    ${response}    200
    # Resource creation
    ${body}=    Set Variable    {"title": "New", "body": "Content", "userId": 1}
    ${response}=    Send POST Request    /posts    ${body}
    Response Status Should Be    ${response}    201
