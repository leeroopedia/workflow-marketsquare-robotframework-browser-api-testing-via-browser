*** Settings ***
Documentation       Tests demonstrating direct HTTP API requests using the Browser
...                 library's HTTP keyword. Requests execute within the browser page
...                 context, inheriting cookies and session state.
Library             Browser
Library             Collections
Resource            ../resources/keywords/api_testing.resource

Suite Setup         Setup API Testing Context
...                     base_url=https://jsonplaceholder.typicode.com
...                     headless=${True}
Suite Teardown      Teardown API Testing Context


*** Test Cases ***
GET Request Returns List Of Posts
    [Documentation]    Sends a GET request to a REST API and validates the response.
    ${response}=    Send GET Request    /posts
    Response Should Be OK    ${response}
    Response Status Should Be    ${response}    200
    Should Be True    len($response.body) > 0
    ...    msg=Expected non-empty list of posts

GET Single Resource By ID
    [Documentation]    Fetches a single resource by ID and validates its structure.
    ${response}=    Send GET Request    /posts/1
    Response Should Be OK    ${response}
    Response Body Should Contain Key    ${response}    userId
    Response Body Should Contain Key    ${response}    id
    Response Body Should Contain Key    ${response}    title
    Response Body Should Contain Key    ${response}    body
    Response Body Value Should Be    ${response}    id    1

POST Request Creates New Resource
    [Documentation]    Sends a POST request with a JSON body and validates the creation response.
    ${body}=    Set Variable    {"title": "Test Post", "body": "Test content", "userId": 1}
    ${response}=    Send POST Request    /posts    ${body}
    Response Status Should Be    ${response}    201
    Response Body Should Contain Key    ${response}    id
    Response Body Value Should Be    ${response}    title    Test Post

PUT Request Updates Existing Resource
    [Documentation]    Sends a PUT request to update an existing resource.
    ${body}=    Set Variable    {"id": 1, "title": "Updated Title", "body": "Updated body", "userId": 1}
    ${response}=    Send PUT Request    /posts/1    ${body}
    Response Should Be OK    ${response}
    Response Body Value Should Be    ${response}    title    Updated Title

PATCH Request Partially Updates Resource
    [Documentation]    Sends a PATCH request to partially update a resource.
    ${body}=    Set Variable    {"title": "Patched Title"}
    ${response}=    Send PATCH Request    /posts/1    ${body}
    Response Should Be OK    ${response}
    Response Body Value Should Be    ${response}    title    Patched Title

DELETE Request Removes Resource
    [Documentation]    Sends a DELETE request and validates the response status.
    ${response}=    Send DELETE Request    /posts/1
    Response Should Be OK    ${response}

GET Request With Custom Headers
    [Documentation]    Sends a GET request with additional custom headers.
    &{custom_headers}=    Create Dictionary
    ...    X-Custom-Header=test-value
    ...    Accept=application/json
    ${response}=    Send GET Request    /posts/1    headers=${custom_headers}
    Response Should Be OK    ${response}

Nested Resource Request
    [Documentation]    Fetches nested resources (comments for a specific post).
    ${response}=    Send GET Request    /posts/1/comments
    Response Should Be OK    ${response}
    Should Be True    len($response.body) > 0
    ...    msg=Expected comments for post 1

Query Parameter Request
    [Documentation]    Sends a GET request with query parameters in the URL.
    ${response}=    Send GET Request    /comments?postId=1
    Response Should Be OK    ${response}
    Should Be True    len($response.body) > 0
    FOR    ${comment}    IN    @{response.body}
        Should Be Equal As Integers    ${comment}[postId]    1
    END
