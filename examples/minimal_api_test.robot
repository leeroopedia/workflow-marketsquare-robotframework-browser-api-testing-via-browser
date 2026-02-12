*** Settings ***
Documentation       Minimal example showing the simplest API test via Browser library.
...                 Run with: robot examples/minimal_api_test.robot
Library             Browser


*** Test Cases ***
Simple GET Request
    [Documentation]    The simplest possible API test using the Browser library.
    New Browser    chromium    headless=${True}
    New Context    baseURL=https://jsonplaceholder.typicode.com
    New Page
    ${response}=    HTTP    /posts/1
    Should Be Equal As Integers    ${response.status}    200
    Should Be Equal As Integers    ${response.body}[id]    1
    Log    Title: ${response.body}[title]
    Close Browser    ALL

Simple POST Request
    [Documentation]    Demonstrates sending a POST request with JSON body.
    New Browser    chromium    headless=${True}
    New Context    baseURL=https://jsonplaceholder.typicode.com
    New Page
    ${body}=    Set Variable    {"title": "Hello", "body": "World", "userId": 1}
    ${response}=    HTTP    /posts    method=POST    body=${body}
    Should Be Equal As Integers    ${response.status}    201
    Should Be Equal    ${response.body}[title]    Hello
    Close Browser    ALL
