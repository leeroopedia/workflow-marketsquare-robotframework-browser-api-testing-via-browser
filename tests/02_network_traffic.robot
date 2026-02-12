*** Settings ***
Documentation       Tests demonstrating network traffic interception and monitoring
...                 using Promise To / Wait For patterns with the Browser library.
...                 These patterns are essential for capturing API calls triggered
...                 by user interactions on the page.
Library             Browser
Library             Collections
Resource            ../resources/keywords/api_testing.resource
Resource            ../resources/keywords/network_traffic.resource

Suite Setup         Setup API Testing Context
...                     base_url=https://jsonplaceholder.typicode.com
...                     headless=${True}
Suite Teardown      Teardown API Testing Context


*** Test Cases ***
Capture Response During Navigation
    [Documentation]    Captures the HTTP response when navigating to a URL.
    ...    Uses the Promise To + Wait For pattern to catch the navigation response.
    ${promise}=    Promise To    Wait For Response    matcher=**/posts/1    timeout=30s
    Go To    https://jsonplaceholder.typicode.com/posts/1
    ${response}=    Wait For    ${promise}
    Should Be Equal As Integers    ${response.status}    200

Wait For Response With Glob Pattern
    [Documentation]    Uses a glob pattern to match network responses.
    ${promise}=    Promise To    Wait For Response    matcher=**/posts/*    timeout=30s
    Go To    https://jsonplaceholder.typicode.com/posts/1
    ${response}=    Wait For    ${promise}
    Should Be True    ${response.ok}

Wait For Request Captures Outgoing Request
    [Documentation]    Captures an outgoing request URL using Wait For Request.
    ${promise}=    Promise To    Wait For Request    matcher=**/posts/1    timeout=30s
    Go To    https://jsonplaceholder.typicode.com/posts/1
    ${request}=    Wait For    ${promise}
    Should Contain    ${request}    posts/1

Wait For Navigation To Target URL
    [Documentation]    Waits for page navigation to complete to a specific URL.
    Go To    https://jsonplaceholder.typicode.com
    Wait For Navigation    **/posts/1    timeout=30s
    ...    wait_until=load

Synchronous Response Capture
    [Documentation]    Demonstrates the synchronous Wait For Response pattern
    ...    where the response is captured after the triggering action.
    Go To    https://jsonplaceholder.typicode.com/posts/1
    Wait For Response    matcher=**/posts/1    timeout=10s
